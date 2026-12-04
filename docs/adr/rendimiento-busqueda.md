# ADR-0003: Optimización del rendimiento en la búsqueda de vacantes

**Estado:** Propuesto, pendiente de validación

## 1. Contexto

EmpleoU permitirá que estudiantes y egresados busquen
ofertas laborales utilizando filtros como ciudad,
área, modalidad y salario.

Uno de los principales retos del proyecto es que las
búsquedas respondan rápidamente, incluso cuando
varios usuarios consulten las vacantes al mismo tiempo.

## 2. Decisión

Proponemos utilizar PostgreSQL para realizar las
consultas de vacantes y optimizar las búsquedas mediante
índices en los campos utilizados con mayor frecuencia.

Las solicitudes serán procesadas por la API Node.js,
que consultará la base de datos y devolverá los
resultados a la aplicación web.

Antes de incorporar herramientas adicionales,
evaluaremos el rendimiento mediante pruebas de carga.

## 3. Alternativas descartadas

**Alternativa 1: Consultar las vacantes sin optimización.**

Se descartó como solución definitiva porque las
consultas podrían volverse más lentas cuando aumente
la cantidad de registros.

**Alternativa 2: Incorporar Redis desde el inicio.**

Se descartó inicialmente porque agregaría otro
servicio para administrar.

Primero comprobaremos si PostgreSQL puede cumplir
el objetivo de rendimiento mediante consultas
optimizadas e índices.

## 4. RNF relacionado

**RNF-02: Rendimiento.**

El 95 % de las búsquedas de vacantes deberá responder
en menos de 500 milisegundos, con 100 usuarios
concurrentes.

Para comprobar este requisito realizaremos pruebas
de carga y mediremos el tiempo de respuesta de las
consultas.

Si no se alcanza el objetivo, revisaremos los índices,
las consultas SQL y los recursos asignados.

## 5. Consecuencias

**Positivas:**
- Aprovecha PostgreSQL, que ya forma parte del proyecto.
- Evita agregar servicios innecesarios inicialmente.
- Permite mejorar las consultas más utilizadas.
- Facilita evaluar el rendimiento con métricas.

**Negativas:**
- Los índices requieren espacio de almacenamiento.
- Pueden aumentar el costo de algunas escrituras.
- Las consultas deben revisarse cuando crezcan los datos.
- El rendimiento todavía necesita validarse con pruebas.

## 6. Condiciones para revisar la decisión

Revisaremos esta decisión si el 95 % de las búsquedas
supera los 500 milisegundos durante pruebas con
100 usuarios concurrentes.

También la revisaremos si aumenta considerablemente
el volumen de vacantes y postulaciones.

En ese caso, evaluaremos nuevas optimizaciones,
la incorporación de Redis o el escalamiento de
los servicios.

