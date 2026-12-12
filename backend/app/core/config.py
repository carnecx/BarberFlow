from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "BarberFlow API"
    api_prefix: str = "/api"
    frontend_origin: str = "http://localhost:5173"
    database_url: str = "mysql+pymysql://barberflow:change_me@localhost:3306/barberflow"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()

