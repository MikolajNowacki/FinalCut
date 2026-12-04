# FinalCut

FinalCut is a web application for cataloguing movies and TV series, where users rate productions on a 0 to 5 scale (overall or in five detailed categories), write reviews, comment and build their own lists, while moderators and administrators keep the content in order. The backend is built with Java and Spring Boot on top of PostgreSQL, using plain SQL without an ORM and keeping core business rules in the database itself.

## Local database

```bash
cp .env.example .env
docker compose up -d
```
