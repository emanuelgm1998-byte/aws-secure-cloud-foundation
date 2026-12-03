![AWS Secure Cloud Foundation](assets/banner.es.png)

# AWS Secure Cloud Foundation

AWS Secure Cloud Foundation 1.0.0 entrega una base Terraform para una cuenta AWS y una región comercial. Incluye VPC en dos zonas de disponibilidad, subredes públicas, privadas y aisladas, estado S3 con bloqueo y controles de auditoría activables.

## Arquitectura

La ruta de salida depende de la capa de red. Las subredes públicas tienen ruta al Internet Gateway, las de aplicación pueden incorporar NAT o un endpoint S3 y las de datos conservan la ruta local. Cada perfil usa una clave de estado distinta en S3. El bootstrap configura por separado los roles de planificación y despliegue.

![Arquitectura regional de la plataforma](architecture/diagrams/high-level.es.svg)

La guía recorre el tráfico entre capas, la entrega de registros, las dependencias de Terraform y el paso de un plan cifrado a su aplicación aprobada. [Arquitectura y cinco diagramas](architecture/ARCHITECTURE.es.md)

## Perfiles de despliegue

- **Starter** prepara la red y admite presupuesto y auditoría configurable.
- **Professional** activa CloudTrail, cifrado KMS, Flow Logs, alarma CloudWatch y endpoint S3 en su configuración de ejemplo.
- **Enterprise** añade GuardDuty, AWS Config y Security Hub CSPM.

Los tres perfiles comparten código. Copia los archivos de ejemplo del perfil y ajusta las variables de cuenta, red y costos. Ejecuta `pwsh -File scripts/validate.ps1` o `bash scripts/validate.sh` para revisar el repositorio localmente. El [informe de validación](VALIDATION.md) identifica los controles comprobados y los pendientes.

Para un despliegue futuro autorizado, prepara el estado remoto, confirma la identidad y revisa el plan guardado antes de aprobar. Consulta la [guía de despliegue](docs/DEPLOYMENT.md), el [modelo de costos](COST-ESTIMATION.md) y la [ficha comercial](docs/COMMERCIAL.md). La licencia definitiva queda pendiente de aprobación del propietario.

## Estado de validación

Pasaron cinco pruebas Terraform con proveedores simulados y cinco pruebas unitarias del control del plan. Checkov registró 14 comprobaciones fallidas y ninguna omitida. La integración en AWS y la aprobación en GitHub siguen pendientes de verificación en un entorno autorizado. [Hallazgos por regla](docs/SCAN-FINDINGS.md)

[English README](README.md)


## Autor y credenciales

**Emanuel Gonzalez Michea** · [LinkedIn](https://www.linkedin.com/in/emanuel-gonzalez-michea/) · [GitHub](https://github.com/emanuelgm1998-byte)

Selecciona una insignia para verificar su emisión en Credly.

<a href="https://www.credly.com/badges/c7b45e88-75bf-41cf-9637-da95e00c4543"><img src="assets/aws-developer.png" width="126" height="126" alt="AWS Certified Developer – Associate" title="AWS Certified Developer – Associate"></a>
<a href="https://www.credly.com/badges/896d0fff-96f8-4eb8-8428-bc3d9430b7ce"><img src="assets/security-plus.png" width="126" height="126" alt="CompTIA Security+ ce Certification" title="CompTIA Security+ ce Certification"></a>
