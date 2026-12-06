FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY . .
RUN flutter create --platforms=web . && flutter pub get
ARG API_URL=http://localhost:8080
RUN flutter build web --release --dart-define=API_URL=${API_URL}

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
