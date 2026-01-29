import io, base64
import qrcode
from fastapi import Request

def build_download_url(request: Request, otp_hash: str):
    base_url = str(request.base_url).rstrip("/")
    return f"{base_url}/files/download/{otp_hash}"

def generate_qr_base64(data: str):
    qr = qrcode.make(data)
    buffer = io.BytesIO()
    qr.save(buffer, format="PNG")
    return base64.b64encode(buffer.getvalue()).decode()