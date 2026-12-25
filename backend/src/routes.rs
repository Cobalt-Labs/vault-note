use std::path::PathBuf;

use axum::{Router, routing::{delete, get as get_route, post}};
use tower_http::{
    cors::{Any, CorsLayer},
    services::{ServeDir, ServeFile},
};

use crate::handlers::note::{delete_note, list_notes, save_note};
use crate::store::{new_store, NoteStore};

pub async fn router() -> Router {
    let store: NoteStore = new_store();

    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    let api = Router::new()
        .route("/api/notes", post(save_note).get(get_route(list_notes)))
        .route("/api/notes/{id}", delete(delete_note))
        .layer(cors)
        .with_state(store);

    let static_dir = PathBuf::from(
        std::env::var("STATIC_DIR").unwrap_or_else(|_| "frontend/dist".to_string()),
    );
    if static_dir.join("index.html").exists() {
        let index_file = static_dir.join("index.html");
        let static_service = ServeDir::new(&static_dir).fallback(ServeFile::new(index_file));
        api.fallback_service(static_service)
    } else {
        api
    }
}
