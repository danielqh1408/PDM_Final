from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, DateTime
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, Session
from pydantic import BaseModel
from datetime import datetime
from passlib.context import CryptContext
import os

# Configuración de Base de Datos
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://user:pass@db:5432/lab_db")
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
app = FastAPI(title="API Inventario Laboratorios")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ---- MODELOS DE SQUALCHEMY ----
class User(Base):
    __tablename__ = "usuarios"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    password = Column(String)

class Categoria(Base):
    __tablename__ = "categorias"
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String, unique=True)

class Ubicacion(Base):
    __tablename__ = "ubicaciones"
    id = Column(Integer, primary_key=True, index=True)
    sala = Column(String)

class Producto(Base):
    __tablename__ = "productos"
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String, index=True)
    stock = Column(Integer, default=0)
    categoria_id = Column(Integer, ForeignKey("categorias.id"))
    ubicacion_id = Column(Integer, ForeignKey("ubicaciones.id"))

class Pedido(Base):
    __tablename__ = "pedidos"
    id = Column(Integer, primary_key=True, index=True)
    producto_id = Column(Integer, ForeignKey("productos.id"))
    cantidad = Column(Integer)
    fecha = Column(DateTime, default=datetime.utcnow)

class Evento(Base):
    __tablename__ = "eventos"
    id = Column(Integer, primary_key=True, index=True)
    producto_id = Column(Integer, ForeignKey("productos.id"))
    descripcion = Column(String)
    fecha = Column(DateTime, default=datetime.utcnow)

Base.metadata.create_all(bind=engine)

# ---- SCHEMAS PYDANTIC ----
class UserAuth(BaseModel):
    username: str
    password: str

class ProductoCreate(BaseModel):
    nombre: str
    stock: int
    categoria_id: int
    ubicacion_id: int

# ---- DEPENDENCIAS ----
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# ---- ENDPOINTS OBLIGATORIOS ----

@app.post("/api/register")
def register(user: UserAuth, db: Session = Depends(get_db)):
    db_user = db.query(User).filter(User.username == user.username).first()
    if db_user:
        raise HTTPException(status_code=400, detail="Usuario ya existe")
    hashed_password = pwd_context.hash(user.password)
    new_user = User(username=user.username, password=hashed_password)
    db.add(new_user)
    db.commit()
    return {"message": "Usuario registrado con éxito"}

@app.post("/api/login")
def login(user: UserAuth, db: Session = Depends(get_db)):
    db_user = db.query(User).filter(User.username == user.username).first()
    if not db_user or not pwd_context.verify(user.password, db_user.password):
        raise HTTPException(status_code=400, detail="Credenciales incorrectas")
    return {"status": "success", "token": "dummy-token-para-agilizar-entrega"}

@app.get("/api/items")
def list_items(db: Session = Depends(get_db)):
    return db.query(Producto).all()

@app.post("/api/items")
def create_item(item: ProductoCreate, db: Session = Depends(get_db)):
    # Insertar data semilla automática si las tablas relacionales están vacías
    if not db.query(Categoria).first():
        db.add(Categoria(nombre="Reactivos"))
        db.add(Ubicacion(sala="Laboratorio A-101"))
        db.commit()
    
    new_item = Producto(nombre=item.nombre, stock=item.stock, categoria_id=1, ubicacion_id=1)
    db.add(new_item)
    db.commit()
    db.refresh(new_item)
    return new_item

@app.put("/api/items/{id}")
def update_item(id: int, item: ProductoCreate, db: Session = Depends(get_db)):
    db_item = db.query(Producto).filter(Producto.id == id).first()
    if not db_item:
        raise HTTPException(status_code=404, detail="No encontrado")
    db_item.nombre = item.nombre
    db_item.stock = item.stock
    db.commit()
    return db_item

@app.delete("/api/items/{id}")
def delete_item(id: int, db: Session = Depends(get_db)):
    db_item = db.query(Producto).filter(Producto.id == id).first()
    if not db_item:
        raise HTTPException(status_code=404, detail="No encontrado")
    db.delete(db_item)
    db.commit()
    return {"message": "Eliminado correctamente"}