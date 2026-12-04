

## 5. Requisitos no funcionales

Los valores siguientes son objetivos de diseño pendientes de validación. Cada requisito define el atributo de calidad, la métrica, el umbral, la condición de carga y el método de verificación.

### RNF-01. Disponibilidad

- **Atributo:** disponibilidad.
- **Métrica:** porcentaje del tiempo en que la aplicación responde correctamente a una comprobación HTTP que pasa por el proxy, llega a la API y verifica la conexión con PostgreSQL.
- **Umbral numérico:** al menos **99,5 %** en un mes de 30 días, equivalente a un máximo de **3 horas y 36 minutos** de indisponibilidad.
- **Condición de carga:** entorno de operación continua durante 30 días, con tráfico habitual y picos de hasta **100 usuarios concurrentes**.
- **Verificación:** consultar `/api/health` desde fuera de la instancia cada minuto y calcular el porcentaje de comprobaciones exitosas del periodo. Registrar como fallidas las solicitudes sin respuesta o con un estado distinto de HTTP 200.

### RNF-02. Rendimiento

- **Atributo:** rendimiento.
- **Métrica:** percentil 95 (p95) del tiempo de respuesta de las búsquedas filtradas, medido desde el cliente.
- **Umbral numérico:** **p95 inferior a 500 ms**.
- **Condición de carga:** **100 usuarios concurrentes** durante **15 minutos**, con **10.000 vacantes** de prueba y combinaciones de filtros por área, ciudad, modalidad y salario.
- **Verificación:** ejecutar una prueba de carga contra el endpoint de búsqueda a través del proxy y registrar el p95 y los errores HTTP. La prueba debe devolver resultados válidos y cumplir el umbral de latencia.

### RNF-03. Escalabilidad

- **Atributo:** escalabilidad horizontal de la API.
- **Métrica:** relación entre las solicitudes de búsqueda exitosas por segundo que pueden sostener dos réplicas de la API y las que puede sostener una réplica.
- **Umbral numérico:** sostener al menos **2 veces** la capacidad inicial con dos réplicas, con **p95 inferior a 500 ms** y una tasa de errores inferior al **1 %** en ambas mediciones.
- **Condición de carga:** ejecutar pruebas de **15 minutos** por configuración, con **10.000 vacantes** y la misma mezcla de filtros. Mantener el mismo tamaño de recursos por réplica y la misma configuración de PostgreSQL.
- **Verificación:** aumentar la tasa de solicitudes hasta encontrar la mayor carga que cumple los límites de latencia y errores con una réplica. Repetir con dos réplicas detrás del proxy y comparar las solicitudes exitosas por segundo.

### RNF-04. Seguridad

- **Atributo:** confidencialidad y control de acceso.
- **Métrica:** número de accesos no autorizados exitosos a hojas de vida, datos personales u operaciones restringidas por rol.
- **Umbral numérico:** **0 accesos no autorizados exitosos**.
- **Condición de carga:** ejecutar al menos **30 intentos de acceso** en un entorno de pruebas con datos ficticios. Incluir solicitudes sin sesión, con roles sin permiso y de representantes que intenten consultar postulaciones de otra empresa.
- **Verificación:** ejecutar una matriz de pruebas por rol sobre la API y la descarga de archivos. Comprobar que las solicitudes indebidas se rechacen sin devolver datos protegidos y que las solicitudes permitidas sí funcionen.

### RNF-05. Recuperación

- **Atributo:** capacidad de recuperación.
- **Métrica:** objetivo de tiempo de recuperación (RTO) y objetivo de punto de recuperación (RPO). El RTO mide cuánto tarda en restablecerse el servicio. El RPO mide cuánto retroceden los datos recuperados respecto al momento del fallo.
- **Umbral numérico:** **RTO ≤ 60 minutos** y **RPO ≤ 15 minutos**.
- **Condición de carga:** simular la pérdida de PostgreSQL en un entorno de pruebas con **10.000 vacantes** y **10 postulaciones confirmadas por minuto** durante los 30 minutos previos al fallo.
- **Verificación:** restaurar la base con el mecanismo de respaldo previsto. Medir el tiempo desde el fallo hasta que la aplicación vuelva a consultar y registrar postulaciones. Comparar los registros recuperados con el registro de operaciones previas al fallo para determinar cuánto se perdió.

### RNF-06. Observabilidad

- **Atributo:** capacidad de detección de fallos.
- **Métrica:** tiempo transcurrido entre el inicio de una falla y la recepción de una alerta que identifique el servicio afectado.
- **Umbral numérico:** **5 minutos o menos** por cada falla probada.
- **Condición de carga:** en un entorno de pruebas con **20 usuarios concurrentes**, simular por separado una caída de la API y una pérdida de conexión entre la API y PostgreSQL.
- **Verificación:** registrar la hora de cada falla simulada y la hora de recepción de la alerta. Comprobar que la alerta identifique la API o la conexión a la base, según corresponda.

### RNF-07. Costo

- **Atributo:** eficiencia de costos.
- **Métrica:** costo mensual estimado de los recursos de AWS usados por el entorno básico de EmpleoU, en dólares estadounidenses.
- **Umbral numérico:** **máximo USD 30 al mes**, antes de impuestos y sin descontar créditos promocionales.
- **Condición de carga:** estimar un mes de **730 horas** con la configuración real del entorno básico e incluir los recursos facturables, como cómputo, almacenamiento, IPv4 pública y transferencia de datos, según corresponda. Calcular también el escenario con la instancia detenida y los recursos que permanezcan aprovisionados.
- **Verificación:** registrar en `docs/despliegue.md` la región, los recursos, los supuestos y el costo estimado de ambos escenarios. Comparar la estimación de operación continua con el límite de USD 30 y contrastarla con el gasto acumulado en AWS Billing → Bills.

### RNF-08. Integridad de postulaciones

- **Atributo:** integridad de datos.
- **Métrica:** número de postulaciones duplicadas para una misma combinación de estudiante o egresado y vacante.
- **Umbral numérico:** **0 duplicados**, con **1 sola postulación persistida** cuando se repite una solicitud válida.
- **Condición de carga:** enviar **20 solicitudes concurrentes** del mismo usuario para la misma vacante y repetir la prueba con **10 combinaciones distintas** de usuario y vacante.
- **Verificación:** enviar las solicitudes a través de la API y consultar PostgreSQL después de cada prueba. Confirmar que exista exactamente una postulación por combinación y que los reintentos no creen registros adicionales.

## 6. Consideraciones arquitectónicas

La aplicación base incluye una interfaz web, una API REST, PostgreSQL y un proxy Nginx. Docker Compose permite ejecutar estos servicios y mantener la API y la base de datos en redes internas.

El diseño del proyecto contempla almacenar usuarios, vacantes y postulaciones en PostgreSQL, incorporar almacenamiento privado para hojas de vida y utilizar un servicio externo de correo para notificaciones. El equipo evaluará Redis, Prometheus y Grafana según las necesidades de rendimiento y observabilidad.

## 7. Estado del documento

Este documento define los requisitos de diseño de EmpleoU. El equipo debe validar los escenarios y umbrales propuestos, ejecutar las pruebas y registrar los resultados obtenidos.