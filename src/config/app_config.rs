use dotenvy::dotenv;
use std::env;

#[derive(Debug)]
pub struct AppConfig {
    pub database_url: String,
    pub server_address: String,
}

impl AppConfig {
    pub fn load() -> Self {
        dotenv().ok();

        let database_url = env::var("DATABASE_URL")
            .expect("❌ DATABASE_URL not set in .env");
        let server_address = env::var("SERVER_ADDRESS")
            .expect("❌ SERVER_ADDRESS not set in .env");

        AppConfig {
            database_url,
            server_address,
        }
    }
}
