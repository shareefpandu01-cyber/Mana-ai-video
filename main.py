import os, uuid, sqlite3, hashlib
from pathlib import Path
from fastapi import FastAPI, HTTPException, Header
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field
from dotenv import load_dotenv

load_dotenv()
app=FastAPI(title="Mana AI Video - Complete Starter")
DB="mana.db"; OUT=Path("outputs"); OUT.mkdir(exist_ok=True)

def db():
    c=sqlite3.connect(DB); c.row_factory=sqlite3.Row; return c
def init():
    c=db()
    c.execute("CREATE TABLE IF NOT EXISTS users(id TEXT PRIMARY KEY,email TEXT UNIQUE,password TEXT,credits INTEGER)")
    c.execute("CREATE TABLE IF NOT EXISTS videos(id TEXT PRIMARY KEY,user_id TEXT,prompt TEXT,status TEXT,video_url TEXT)")
    c.commit(); c.close()
init()

class Auth(BaseModel):
    email:str; password:str=Field(min_length=6)
class Gen(BaseModel):
    prompt:str=Field(min_length=1); category:str="Story"; style:str="Cinematic"; voice:str="Telugu Female"

def token(email): return hashlib.sha256(("mana:"+email).encode()).hexdigest()
def user_from(h):
    if not h: raise HTTPException(401,"Login required")
    c=db(); r=c.execute("SELECT * FROM users WHERE id=?",(h,)).fetchone(); c.close()
    if not r: raise HTTPException(401,"Invalid session")
    return r

@app.get("/health")
def health(): return {"ok":True,"app":"Mana AI Video"}

@app.post("/api/signup")
def signup(a:Auth):
    c=db()
    if c.execute("SELECT 1 FROM users WHERE email=?",(a.email,)).fetchone(): raise HTTPException(409,"Email already exists")
    uid=str(uuid.uuid4()); c.execute("INSERT INTO users VALUES(?,?,?,?)",(uid,a.email,hashlib.sha256(a.password.encode()).hexdigest(),100)); c.commit(); c.close()
    return {"token":uid,"credits":100}

@app.post("/api/login")
def login(a:Auth):
    c=db(); r=c.execute("SELECT * FROM users WHERE email=? AND password=?",(a.email,hashlib.sha256(a.password.encode()).hexdigest())).fetchone(); c.close()
    if not r: raise HTTPException(401,"Invalid email or password")
    return {"token":r["id"],"credits":r["credits"]}

@app.get("/api/me")
def me(authorization:str|None=Header(default=None)):
    r=user_from(authorization); return {"email":r["email"],"credits":r["credits"]}

@app.post("/api/generate")
def generate(g:Gen, authorization:str|None=Header(default=None)):
    u=user_from(authorization)
    c=db(); r=c.execute("SELECT credits FROM users WHERE id=?",(u["id"],)).fetchone()
    if r["credits"]<10: c.close(); raise HTTPException(402,"Not enough credits")
    vid=str(uuid.uuid4())
    c.execute("UPDATE users SET credits=credits-10 WHERE id=?",(u["id"],))
    c.execute("INSERT INTO videos VALUES(?,?,?,?,?)",(vid,u["id"],g.prompt,"queued",None)); c.commit(); c.close()
    # Hook your chosen video provider here. This starter records the job safely.
    return {"video_id":vid,"status":"queued","credits_charged":10}

@app.get("/api/videos")
def videos(authorization:str|None=Header(default=None)):
    u=user_from(authorization); c=db()
    rows=c.execute("SELECT id,prompt,status,video_url FROM videos WHERE user_id=? ORDER BY rowid DESC",(u["id"],)).fetchall(); c.close()
    return [dict(x) for x in rows]

@app.get("/api/videos/{vid}")
def video(vid:str,authorization:str|None=Header(default=None)):
    u=user_from(authorization); c=db(); r=c.execute("SELECT * FROM videos WHERE id=? AND user_id=?",(vid,u["id"])).fetchone(); c.close()
    if not r: raise HTTPException(404,"Video not found")
    return dict(r)

@app.post("/api/credits/dev-add")
def add_credits(authorization:str|None=Header(default=None)):
    # Development-only credit top-up. Replace with a real payment webhook.
    u=user_from(authorization); c=db(); c.execute("UPDATE users SET credits=credits+100 WHERE id=?",(u["id"],)); c.commit()
    n=c.execute("SELECT credits FROM users WHERE id=?",(u["id"],)).fetchone()["credits"]; c.close()
    return {"credits":n}

@app.get("/api/files/{filename}")
def file(filename:str):
    p=OUT/filename
    if not p.exists(): raise HTTPException(404,"File not found")
    return FileResponse(p,media_type="video/mp4")
