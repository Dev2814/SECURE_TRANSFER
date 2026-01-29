from fastapi import FastAPI
from database import engine, Base
from routes import files

app = FastAPI(title="Secure One-Time File Transfer")

@app.on_event("startup")
def startup():
    # print("⏳ Creating database tables...")
    Base.metadata.create_all(bind=engine)
    # print("✅ Tables ready!")

app.include_router(files.router)
