from sqlalchemy import Column, Integer, String, DateTime, Boolean, ForeignKey
from datetime import datetime
from database import Base


class SecureOTP(Base):
    __tablename__ = "secure_otp"

    id = Column(Integer, primary_key=True, index=True)

    # Hashed OTP value (never store raw OTP)
    otp_hash = Column(String(128), unique=True, nullable=False, index=True)

    # Expiry timestamp
    expires_at = Column(DateTime, nullable=False)

    # Whether receiver already attempted / validated
    is_used = Column(Boolean, default=False)

    # Lifecycle state
    # pending -> verified -> completed -> expired
    status = Column(String(20), default="pending")

    created_at = Column(DateTime, default=datetime.utcnow)


class TransferFile(Base):
    __tablename__ = "transfer_files"

    id = Column(Integer, primary_key=True, index=True)

    # Link back to OTP record
    otp_hash = Column(
        String(128),
        ForeignKey("secure_otp.otp_hash", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    filename = Column(String(255), nullable=False)

    filepath = Column(String(500), nullable=False)

    uploaded_at = Column(DateTime, default=datetime.utcnow)
