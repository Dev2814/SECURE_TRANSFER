import os, time, secrets, hashlib, shutil
from datetime import datetime
from fastapi import (
    APIRouter,
    UploadFile,
    File,
    HTTPException,
    BackgroundTasks,
    Request,
    Depends,
)
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session
from sqlalchemy.exc import SQLAlchemyError

from database import SessionLocal, get_db
from models import SecureOTP, TransferFile
from utils import build_download_url, generate_qr_base64

router = APIRouter(prefix="/files", tags=["Secure Transfer"])

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

MAX_FILE_SIZE = 500 * 1024 * 1024

# -------- OTP FUNCTIONS --------

def generate_otp():
    otp = f"{secrets.randbelow(100000):05d}"
    expiry = time.time() + 180
    return otp, expiry


def hash_otp(otp: str):
    return hashlib.sha256(otp.encode()).hexdigest()


# -------- UPLOAD --------

@router.post("/upload")
async def upload_file(request: Request, file: UploadFile = File(...)):

    db: Session = SessionLocal()

    try:
        # ---- mark processing ----
        otp, expiry_ts = generate_otp()
        otp_hash = hash_otp(otp)
        expiry = datetime.utcfromtimestamp(expiry_ts)

        otp_record = SecureOTP(
            otp_hash=otp_hash,
            expires_at=expiry,
            is_used=False,
            status="processing",
        )

        db.add(otp_record)
        db.commit()

        # ---- file size ----
        file.file.seek(0, os.SEEK_END)
        size = file.file.tell()
        file.file.seek(0)

        if size > MAX_FILE_SIZE:
            raise HTTPException(413, "File exceeds 500MB limit")

        # ---- save file ----
        safe_name = f"{int(time.time())}_{file.filename}"
        file_path = os.path.join(UPLOAD_DIR, safe_name)

        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        new_file = TransferFile(
            otp_hash=otp_hash,
            filename=file.filename,
            filepath=file_path,
        )

        db.add(new_file)

        # ---- now available ----
        otp_record.status = "available"
        db.commit()

        expires_in = int(expiry_ts - time.time())

        download_url = build_download_url(request, otp_hash)
        qr_base64 = generate_qr_base64(download_url)

        return {
            "otp": otp,
            "expires_in_seconds": expires_in,
            "download_url": download_url,
            "qr_code_base64": qr_base64,
        }

    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(500, "Database error")

    finally:
        db.close()


# -------- DOWNLOAD --------

@router.get("/download/{otp_hash}")
def download_file(
    otp_hash: str,
    background_tasks: BackgroundTasks,
):

    db: Session = SessionLocal()

    try:
        otp = (
            db.query(SecureOTP)
            .filter(SecureOTP.otp_hash == otp_hash)
            .first()
        )

        if not otp:
            raise HTTPException(404, "Invalid download link")

        if otp.expires_at < datetime.utcnow():
            db.delete(otp)
            db.commit()
            raise HTTPException(400, "OTP expired")

        if otp.is_used:
            raise HTTPException(400, "File already downloaded")

        file = (
            db.query(TransferFile)
            .filter(TransferFile.otp_hash == otp_hash)
            .first()
        )

        if not file or not os.path.exists(file.filepath):
            raise HTTPException(404, "File not found")

        # ---- mark completed ----
        otp.is_used = True
        otp.status = "Transfer completed"
        db.commit()

        # ---- auto delete after 5 min ----
        def cleanup():
            time.sleep(300)
            db2 = SessionLocal()
            rec = (
                db2.query(SecureOTP)
                .filter_by(otp_hash=otp_hash)
                .first()
            )
            if rec:
                db2.delete(rec)
                db2.commit()
            db2.close()

        background_tasks.add_task(cleanup)

        return FileResponse(
            path=file.filepath,
            filename=file.filename,
            media_type="application/octet-stream",
        )

    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(500, "Database error")

    finally:
        db.close()


# -------- STATUS --------

@router.get("/transfer/status/{otp_hash}")
def transfer_status(
    otp_hash: str,
    db: Session = Depends(get_db),
):

    otp = (
        db.query(SecureOTP)
        .filter(SecureOTP.otp_hash == otp_hash)
        .first()
    )

    # invalid or auto-deleted
    if not otp:
        return {"status": "invalid"}

    # expired unused -> delete immediately
    if otp.expires_at < datetime.utcnow() and not otp.is_used:
        db.delete(otp)
        db.commit()
        return {"status": "invalid"}

    return {"status": otp.status}
