# ADR-0001: Aislamiento de servicios mediante redes Docker

**Estado:** Aceptado para la arquitectura inicial

## 1. Contexto

EmpleoU maneja información de estudiantes, empresas,
vacantes y postulaciones. Por esta razón, necesitamos
evitar que la API y la base de datos estén expuestas
directamente a internet.

## 2. Decisión

Decidimos utilizar Docker Compose con tres servicios:
proxy Nginx, API Node.js y base de datos PostgreSQL.

Los servicios se conectan mediante tres redes:
publica, aplicacion y datos.

Solo el proxy publica un puerto hacia el exterior.
La API se comunica con el proxy y la base de datos,
mientras que PostgreSQL permanece en una red interna.

## 3. Alternativas descartadas

**Alternativa 1: Publicar todos los puertos.**

Se descartó porque permitiría conexiones directas
desde el exterior a la API y PostgreSQL, aumentando
los riesgos de seguridad.

**Alternativa 2: Utilizar una sola red Docker.**

Se descartó porque todos los servicios compartirían
la misma red, sin separación entre aplicación y datos.

## 4. RNF relacionado

RNF-04: Seguridad.

El sistema debe proteger las hojas de vida y los
datos personales frente a accesos no autorizados.

Esta decisión ayuda a reducir la exposición de los
servicios, aunque no reemplaza la autenticación
ni el control de acceso.

## 5. Consecuencias

**Positivas:**
- La base de datos no publica su puerto.
- La API solo recibe tráfico a través del proxy.
- Se separan las comunicaciones entre servicios.

**Negativas:**
- Aumenta la configuración de redes y contenedores.
- Es necesario comprobar la comunicación interna.

## 6. Condiciones para revisar la decisión

Revisaremos esta arquitectura si necesitamos
desplegar los servicios en diferentes servidores,
implementar nuevas conexiones externas o cambiar
a servicios administrados en AWS.

