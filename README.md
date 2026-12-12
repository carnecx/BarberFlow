# BarberFlow

BarberFlow es una aplicación web para organizar la operación diaria de una barbería. El sistema permitirá administrar clientes, barberos, citas, tipos de corte, precios, cancelaciones, inasistencias, multas y pagos desde una interfaz web.

## Tecnologías

- **Frontend:** React, TypeScript y Vite.
- **Backend:** Python y FastAPI.
- **Base de datos:** MySQL 8.0.16 o posterior.

## Funcionalidades previstas

- Calendario y administración de citas.
- Registro de clientes y barberos.
- Catálogo de servicios y precios configurables por administración.
- Duración asignada por el barbero a cada cita.
- Registro de cancelaciones e inasistencias y aplicación de multas configurables.
- Registro de pagos relacionados con citas y multas.
- Acceso según el rol del usuario.

## Estructura del proyecto

```text
BarberFlow/
├── backend/
│   ├── app/
│   │   ├── api/routes/   # Endpoints de la API
│   │   ├── core/         # Configuración común
│   │   ├── db/           # Base declarativa y conexión a MySQL
│   │   ├── models/       # Modelos de base de datos
│   │   ├── schemas/      # Validación de entrada y salida
│   │   └── services/     # Reglas de negocio
│   ├── .env.example      # Variables de ejemplo para la API
│   └── requirements.txt  # Dependencias de Python
├── database/
│   └── schema.sql        # Esquema inicial para MySQL
└── frontend/
    ├── src/
    │   ├── assets/       # Recursos estáticos
    │   ├── components/   # Componentes reutilizables
    │   ├── features/     # Funcionalidades por área
    │   ├── layouts/      # Estructuras visuales
    │   ├── pages/        # Páginas
    │   ├── services/     # Comunicación con la API
    │   └── types/        # Tipos de TypeScript
    ├── .env.example      # Variables de ejemplo para Vite
    └── package.json      # Dependencias y comandos de frontend
```

## Requisitos previos

Instala estas herramientas antes de iniciar:

- Git.
- Python 3.10 o posterior y `pip`.
- Node.js y npm.
- MySQL Server y MySQL Workbench (o un cliente MySQL equivalente).

Puedes revisar sus versiones desde PowerShell:

```powershell
git --version
py --version
node --version
npm --version
mysql --version
```

## Configuración inicial

### 1. Base de datos

1. Inicia MySQL Server.
2. Abre `database/schema.sql` en MySQL Workbench.
3. Ejecuta el script sobre una base limpia. El script crea la base `barberflow`, sus tablas y algunos valores iniciales.

Si el script se ejecutó parcialmente antes, no vuelvas a ejecutarlo completo sobre las tablas ya creadas. Continúa desde la sentencia que falló o prepara una base vacía.

### 2. Backend

Desde la carpeta raíz del proyecto, crea y activa el entorno virtual e instala las dependencias:

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
Copy-Item .env.example .env
```

Edita `backend/.env` y configura `DATABASE_URL` con el usuario, contraseña, servidor y nombre de la base MySQL de tu equipo. Ejemplo:

```env
DATABASE_URL=mysql+pymysql://usuario:contrasena@localhost:3306/barberflow
```

Inicia la API desde `backend/`:

```powershell
uvicorn app.main:app --reload
```

Direcciones locales:

- API: `http://127.0.0.1:8000`
- Documentación interactiva: `http://127.0.0.1:8000/docs`
- Estado de la API: `http://127.0.0.1:8000/api/health`

### 3. Frontend

Abre otra terminal de PowerShell desde la raíz del proyecto:

```powershell
cd frontend
npm install
Copy-Item .env.example .env
npm run dev
```

Vite mostrará la dirección local en la terminal; normalmente es `http://localhost:5173`. La variable `VITE_API_URL` en `frontend/.env` indica la dirección base de la API.

## Comandos de uso frecuente

### Frontend (`frontend/`)

```powershell
npm run dev       # Servidor de desarrollo
npm run build     # Genera la versión de producción en dist/
npm run preview   # Previsualiza la versión generada
```

### Backend (`backend/`)

```powershell
uvicorn app.main:app --reload  # Inicia la API y recarga al detectar cambios
pip install -r requirements.txt # Instala las dependencias del backend
```

### Git (desde la raíz)

```powershell
git status
git add .
git commit -m "chore: estructura inicial del proyecto"
git push
```

## Estado actual

El repositorio incluye la estructura inicial de React y FastAPI, una pantalla de bienvenida, el endpoint de salud y el esquema inicial de MySQL. La lógica de citas, autenticación, pagos, multas y la conexión de los endpoints con la base de datos se desarrollarán en las siguientes etapas.

## Seguridad de configuración

Los archivos `.env` locales están excluidos de Git. No agregues contraseñas reales ni otros secretos al repositorio. Comparte únicamente los archivos `.env.example` con valores ilustrativos.
