## Arquitectura de despliegue

El sistema EmpleoU utiliza una instancia EC2
en AWS para ejecutar tres contenedores Docker:

- Nginx: proxy y servidor web.
- Node.js: API del proyecto.
- PostgreSQL: base de datos.

La comunicación entre los servicios se realiza
mediante redes internas de Docker Compose.

![Diagrama de despliegue](arquitectura/diagrama.jpeg)

## Evidencia de la instancia EC2

En AWS se creó la instancia `empleou-web`,
que corresponde al servidor utilizado para el
despliegue de nuestro proyecto EmpleoU.

La instancia se encuentra en la región
Ohio (us-east-2), en la zona de disponibilidad
us-east-2a y utiliza el tipo t3.micro.

En la siguiente captura se observa la instancia
EC2 en estado Running durante la práctica.

![Instancia EC2 de EmpleoU](despliegue/ec2-instancias.png)

### Tabla de rutas de la subred pública

La subred pública de EmpleoU pertenece a la VPC
EmpleoU-vpc y utiliza el rango 10.0.0.0/20.

Tiene dos rutas configuradas:

- 10.0.0.0/16 hacia local, para la comunicación
  dentro de la VPC.
- 0.0.0.0/0 hacia Internet Gateway
  (igw-019b610d8754f9686), para el tráfico
  destinado a internet.

![Tabla de rutas pública](despliegue/tabla-rutas-publica.png)

## Diferencias entre la arquitectura prevista y el despliegue en AWS

### 1. Situación identificada

Durante la revisión de la infraestructura de EmpleoU encontramos una diferencia entre la arquitectura de despliegue propuesta y la configuración actual de AWS.

La arquitectura contempla que los usuarios accedan a la aplicación mediante Nginx por el puerto 80, mientras que la API Node.js y PostgreSQL permanecen protegidos dentro de la red.

Sin embargo, identificamos que la instancia `empleou-web` está ubicada en la subred `EmpleoU-subnet-private1-us-east-2a`, con dirección privada `10.0.129.9`.

### 2. Configuración encontrada

**VPC:** EmpleoU-vpc (`10.0.0.0/16`).

**Región:** Ohio (`us-east-2`).

**Subred pública:** `EmpleoU-subnet-public1-us-east-2a`, rango `10.0.0.0/20`.

Su tabla de rutas contiene:

- `10.0.0.0/16` → local.
- `0.0.0.0/0` → Internet Gateway (`igw-019b610d8754f9686`).

**Subred privada:** `EmpleoU-subnet-private1-us-east-2a`, rango `10.0.128.0/20`.

Su tabla de rutas contiene únicamente:

- `10.0.0.0/16` → local.

Por lo tanto, la subred privada no tiene configurada una ruta predeterminada hacia internet.

### 3. Reglas del grupo de seguridad

El grupo de seguridad de la instancia EC2 permite:

| Puerto | Origen | Justificación |
|---|---|---|
| 80/TCP | 0.0.0.0/0 | Acceso HTTP a través de Nginx |
| 22/TCP | 186.27.189.220/32 | Administración SSH desde una IP específica |

No existen reglas de entrada para los puertos 3000 y 5432, lo que limita la exposición directa de la API y PostgreSQL.

### 4. Diferencia identificada

Aunque el grupo de seguridad permite HTTP, la instancia se encuentra en una subred que no dispone de una ruta directa hacia internet.

Por esta razón, la configuración revisada no demuestra que EmpleoU sea accesible públicamente mediante la instancia EC2.

Las capturas disponibles muestran que la instancia tuvo una dirección IP pública cuando estuvo encendida, pero todavía debemos verificar cómo se proporcionaba la conectividad.

### 5. Acciones pendientes

Antes de realizar la entrega final, debemos:

- Verificar cómo se debe proporcionar el acceso público a Nginx.
- Comprobar si el despliegue requiere ubicar la instancia en una subred pública o utilizar otro componente de entrada.
- Mantener restringidos los puertos 3000 y 5432.
- Realizar las pruebas de conectividad y aislamiento solicitadas por el profesor.
- Actualizar el diagrama de red para representar la arquitectura definitiva.

### 6. Conclusión

La infraestructura tiene una separación entre subred pública y privada, y el grupo de seguridad restringe los puertos internos de la aplicación.

Sin embargo, existe una diferencia pendiente de resolver relacionada con la conectividad pública de la instancia `empleou-web`.

Esta observación queda documentada para revisar la configuración antes de las pruebas finales del despliegue.