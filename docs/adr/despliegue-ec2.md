# ADR-0002: Despliegue inicial en AWS con EC2 y Docker Compose

**Estado:** Aceptado para el despliegue inicial

## 1. Contexto

EmpleoU necesita ejecutarse en la nube para que los
usuarios puedan acceder a las ofertas laborales y
realizar postulaciones.

También debemos controlar los costos y mantener una
arquitectura sencilla que podamos administrar durante
el desarrollo del proyecto.

## 2. Decisión

Decidimos utilizar inicialmente una instancia EC2 de
AWS con Docker Compose para ejecutar EmpleoU.

La aplicación estará organizada en tres servicios:

- Nginx como proxy y servidor web.
- Node.js para la API.
- PostgreSQL para la base de datos.

Los servicios funcionarán en contenedores separados,
utilizando redes internas para proteger la API y la
base de datos.

## 3. Alternativas descartadas

**Alternativa 1: Servicios administrados de AWS.**

Evaluamos utilizar EC2 para la API, RDS para PostgreSQL
y S3 para almacenar hojas de vida.

Esta alternativa obtuvo un costo estimado de
USD 35,03 mensuales.

Aunque ofrece una mejor separación de servicios,
no la escogimos para el despliegue inicial porque
requiere configurar y administrar más recursos de AWS.

**Alternativa 2: Instalar todos los servicios
directamente en el servidor.**

Se descartó porque dificultaría separar los componentes
y reproducir el mismo entorno en diferentes equipos.

## 4. RNF relacionados

**RNF-07: Costos.**

El proyecto propone inicialmente un presupuesto de
USD 30 mensuales.

La estimación realizada con AWS Pricing Calculator
para una instancia EC2 t3.medium fue de USD 38,89
mensuales, incluyendo almacenamiento, transferencia
y una dirección IPv4 pública.

Este resultado supera el objetivo inicial, por lo que
debemos revisar el presupuesto o ajustar los recursos.

**RNF-01: Disponibilidad.**

El sistema tiene como objetivo alcanzar una
disponibilidad mensual del 99,5 %.

Una sola instancia EC2 no garantiza este nivel de
disponibilidad, por lo que será necesario validar
el comportamiento mediante pruebas.

## 5. Consecuencias

**Positivas:**
- Facilita el despliegue inicial del proyecto.
- Permite ejecutar los servicios con Docker Compose.
- Simplifica la administración de recursos en AWS.
- Facilita reproducir el entorno local en la nube.

**Negativas:**
- Todos los servicios dependen de una sola EC2.
- Una falla del servidor puede detener la aplicación.
- La administración de PostgreSQL queda a nuestro cargo.
- El costo estimado supera el presupuesto inicial.

## 6. Condiciones para revisar la decisión

Revisaremos esta decisión si aumentan los usuarios,
se presentan problemas de disponibilidad o el costo
de administración resulta demasiado alto.

También consideraremos utilizar RDS y S3 si el proyecto
necesita separar los servicios en recursos administrados.

