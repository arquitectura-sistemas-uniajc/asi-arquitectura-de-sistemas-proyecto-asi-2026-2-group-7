# EmpleoU

EmpleoU es una bolsa universitaria de empleo y prácticas que conecta a estudiantes y egresados con oportunidades laborales. La aplicación base permite consultar vacantes y registrar postulaciones. Usa una interfaz web, una API Node.js, PostgreSQL y un proxy Nginx.

## Equipo

- Karen Caicedo
- Briyith Espinosa
- Kevin Barona

Usuarios de GitHub pendientes de confirmar.

## Ejecutar en local

Con Git y Docker Desktop en ejecución, abre una terminal en la raíz del repositorio. En Git Bash:

```bash
[ -f .env ] || cp .env.example .env
```

Si acabas de crear `.env`, define una contraseña local en `DB_PASSWORD`. Si ya inicializaste PostgreSQL, conserva su contraseña. Usa `PUERTO_WEB=8080` o `PUERTO_WEB=8081` si el puerto 8080 está ocupado.

```bash
docker compose up -d --build
docker compose ps
```

Abre [la aplicación](http://localhost:8080) y [la comprobación de salud](http://localhost:8080/api/health). Si configuraste el puerto 8081, úsalo en ambas direcciones. La comprobación de salud debe responder HTTP 200 con `"estado":"ok"`.

## Documentación del Hito 1

- [Requisitos funcionales](docs/requisitos/RF.md)
- [Requisitos no funcionales](docs/requisitos/RNF.md)
- [Índice de diagramas C4](docs/arquitectura/diagramas.md)
- [C1 · Contexto del sistema](docs/arquitectura/NIVEL%201.png)
- [C2 · Contenedores](docs/arquitectura/SEGUNDO%20NIVEL.png)
- [Diagrama de despliegue previsto](docs/despliegue/diagrama_despliegue.jpeg)
- [Despliegue y evidencias de AWS](docs/despliegue/despliegue.md)
- [Manual de ejecución y despliegue](MANUAL.md)

### Decisiones de arquitectura

- [ADR · Aislamiento de red](docs/adr/aislamiento-red.md)
- [ADR · Despliegue en EC2](docs/adr/despliegue-ec2.md)
- [ADR · Rendimiento de búsquedas](docs/adr/rendimiento-busqueda.md)

## Estado de la evidencia

El arranque local se verificó en el puerto 8081

