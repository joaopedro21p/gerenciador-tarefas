# Gerenciador de Tarefas — Flutter + Spring Boot

Projeto prático integrador: Front (Flutter) ↔ API REST (Spring Boot) ↔ Banco (H2/PostgreSQL), empacotado com Docker.

## Rodar localmente (sem Docker)
```bash
# 1) API
cd backend
mvn spring-boot:run            # http://localhost:8080/api/tarefas

# 2) App Flutter
cd frontend
flutter create .               # gera as pastas de plataforma (só na 1ª vez)
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8080
# emulador Android: --dart-define=API_URL=http://10.0.2.2:8080
```

## Rodar com Docker
```bash
docker compose up --build
# Front: http://localhost:8081   |   API: http://localhost:8080/api/tarefas
```

## Endpoints
| Método | Rota | Descrição |
|---|---|---|
| GET | /api/tarefas | Lista tarefas |
| POST | /api/tarefas | Cria tarefa `{ "titulo": "...", "descricao": "..." }` |
| PUT | /api/tarefas/{id} | Atualiza (ex.: concluir) |
| DELETE | /api/tarefas/{id} | Remove |

## Publicação
- **API (Render):** New → Web Service → repositório → Runtime *Docker*, Root Directory `backend`.
  Para banco persistente, crie um PostgreSQL no Render e defina `DB_URL` (formato `jdbc:postgresql://host:5432/banco`), `DB_USER`, `DB_PASSWORD`.
- **Front (Firebase Hosting ou Vercel):**
  `flutter build web --release --dart-define=API_URL=https://SUA-API.onrender.com`
  e publique a pasta `build/web`.

## Arquitetura
Veja `docs/arquitetura.png`.
