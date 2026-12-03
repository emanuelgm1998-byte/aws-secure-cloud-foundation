# Arquitectura de la plataforma

## Cuenta y región

Cada perfil tiene su propio objeto de estado. La VPC regional abarca dos zonas de disponibilidad. El bootstrap administra por separado el bucket de estado y la relación de confianza de GitHub con IAM. Si se activa CloudTrail, el registro multirregión reúne los eventos de administración de la cuenta en el bucket de auditoría.

![Cuenta y región](diagrams/high-level.es.svg)

## Por dónde puede circular un paquete

Cada subred dispone de su propia tabla de rutas. Las públicas tienen salida por el Internet Gateway y mantienen desactivada la asignación automática de IPv4 pública. Las de aplicación pueden acceder a S3 por un gateway endpoint o salir por NAT. Un único NAT reduce el costo fijo, pero hace depender a ambas zonas de la zona donde reside. Un NAT por zona elimina esa dependencia. Las subredes de datos conservan únicamente la ruta local de la VPC. El equipo de la aplicación debe autorizar expresamente el tráfico hacia la base de datos en los grupos de seguridad.

![Por dónde puede circular un paquete](diagrams/network.es.svg)

## Evidencia de auditoría y detección

CloudTrail archiva en S3 los eventos de administración y los archivos de verificación de integridad. AWS Config puede enviar el historial de configuración a otro prefijo del bucket. VPC Flow Logs alimenta CloudWatch Logs, donde un filtro cuenta los registros de flujo rechazados y una alarma evalúa una ventana de cinco minutos. GuardDuty y Security Hub CSPM añaden detección regional y hallazgos de postura. Antes de activarlos conviene identificar quién administra estos servicios en la cuenta.

![Evidencia de auditoría y detección](diagrams/security.es.svg)

## De la revisión al cambio aprobado

Las comprobaciones estáticas se ejecutan sin credenciales AWS. Una ejecución manual desde la rama protegida asume el rol de planificación mediante GitHub OIDC. El workflow cifra el plan guardado para dos destinatarios y registra su huella SHA-256. Tras la revisión, el trabajo de despliegue obtiene una sesión distinta, descifra el artefacto, comprueba la huella y el destino y aplica ese mismo plan. El propietario debe configurar los revisores obligatorios y la protección de rama en GitHub antes de autorizar el acceso a AWS.

![De la revisión al cambio aprobado](diagrams/deployment.es.svg)

## Responsabilidad y dependencias de Terraform

El bootstrap controla el almacenamiento del estado y la federación opcional. La raíz de entornos combina red, cifrado, registros, seguridad, monitoreo y presupuestos. El módulo de registros recibe el identificador de la VPC y la clave de auditoría opcional. Config usa el bucket de archivo y la alarma de CloudWatch usa el grupo de registros de flujo. Starter, Professional y Enterprise seleccionan funciones mediante variables sobre esta misma estructura. Las cargas de trabajo se conectan mediante las salidas de subredes y grupos de seguridad.

![Responsabilidad y dependencias de Terraform](diagrams/components.es.svg)

