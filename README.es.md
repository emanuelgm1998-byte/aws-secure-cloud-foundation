![AWS Secure Cloud Foundation](assets/banner.es.png)

# AWS Secure Cloud Foundation

**Revisa la red, los accesos y la auditoría antes de incorporar la primera aplicación.**

Candidato de ingeniería 1.0.0 · AWS Architecture Series 01/07 · [English](README.md)

Base Terraform reutilizable para equipos que necesitan una red segmentada, identidades de entrega con permisos delimitados y auditoría con costos explícitos. Un mismo código permite revisar la arquitectura y adaptar la configuración de cada entorno.

**Estado de entrega:** Terraform implementado y validación local disponible. Quedan 14 hallazgos de Checkov y la verificación de un despliegue real en AWS. [Evidencia y aceptación](VALIDATION.md)

[Arquitectura](#arquitectura) · [Inicio rápido](#inicio-rápido) · [Validación](#seguridad-y-validación) · [Consultas comerciales](#entrega-y-consultas-comerciales)

## Valor para el negocio

Para responsables de plataforma, equipos SaaS y consultores que necesitan una base común antes de incorporar aplicaciones.

| Necesidad | Mecanismo incluido | Utilidad para el equipo |
| --- | --- | --- |
| Repetir la preparación de entornos | Raíz Terraform compartida y tres perfiles | Revisar un diseño común y ajustar entradas por entorno. |
| Definir la propiedad de los controles | Red segmentada, roles acotados y servicios regionales opcionales | Acordar quién administra cada servicio antes del despliegue. |
| Evaluar el costo de seguridad | Selección explícita de NAT, registros, detección y retención | Revisar costos según los controles y volúmenes elegidos. |

El comprador conserva la cuenta AWS, el estado, las claves y las decisiones operativas. El alcance es una cuenta y una región comercial por estado; la orquestación de una landing zone multicuenta y las aplicaciones requieren trabajo adicional.

### ¿El cambio respeta el plan autorizado?

La creación de una VPC de prueba pasa el control. Un reemplazo detiene el despliegue. En modo de eliminación se rechazan planes que también creen o modifiquen recursos. Los planes aceptados muestran el recuento de acciones sin guardar el JSON.

**Prueba local** · Python 3.10+ · [Código](scripts/check_plan.py) · [Pruebas](tests/unit/test_plan_guard.py)

```sh
python -m unittest discover -s tests/unit -v
```

## Arquitectura

![Arquitectura regional de la plataforma](architecture/diagrams/high-level.es.svg)

Bootstrap administra el estado S3 y los roles OIDC opcionales. La raíz de entorno administra la VPC y los controles regionales. Cada perfil usa una clave de estado independiente. Esta separación permite retirar un entorno conservando el almacén de estado y su historial de recuperación.

La red usa dos zonas de disponibilidad y capas pública, privada de aplicación y aislada de datos. La salida mediante NAT es opcional; las rutas de datos no incluyen salida predeterminada a Internet.

[Arquitectura y cinco diagramas](architecture/ARCHITECTURE.es.md) · [Decisiones](architecture/decisions/README.md) · [Integración de aplicaciones](examples/README.md)

## Capacidades y perfiles

- VPC IPv4, seis tablas de rutas, grupos de seguridad y opciones NAT por zona o compartidas.
- Estado S3 versionado, acceso mediante TLS y bloqueo nativo; roles OIDC separados y sujetos GitHub exactos.
- CloudTrail, Flow Logs, KMS, Config, GuardDuty y Security Hub CSPM configurables.
- Validación local, proveedores simulados y entrega mediante revisión de un plan guardado y cifrado.

| Perfil | Configuración de ejemplo | Uso previsto |
| --- | --- | --- |
| Starter | Red; presupuesto y auditoría opcionales | Entorno inicial con selección explícita de controles. |
| Professional | CloudTrail, KMS, Flow Logs, alarma CloudWatch y endpoint S3 | Base con auditoría y monitoreo. |
| Enterprise | Professional más GuardDuty, Config y Security Hub CSPM | Mayor cobertura regional de detección y postura. |

Todos los ejemplos mantienen NAT desactivado. Los perfiles comparten código y separan entradas y estado. Los servicios de cuenta existentes requieren una revisión de propiedad. [Configuración](docs/CONFIGURATION.md) · [Costos](COST-ESTIMATION.md)

## Inicio rápido

Desde la raíz del repositorio, con Terraform y Python disponibles:

**PowerShell**

```powershell
pwsh -File scripts/validate.ps1
```

**Bash**

```bash
bash scripts/validate.sh
```

La inicialización local necesita acceso al registro público de proveedores. Revisa los requisitos completos en la [guía de despliegue](docs/DEPLOYMENT.md). Después de evaluar los resultados, selecciona un perfil y ajusta cuenta, región, zonas, CIDR, retención y servicios opcionales. El despliegue requiere un entorno autorizado y revisión del plan.

## Seguridad y validación

Las subredes de aplicación y datos no asignan IP pública automáticamente. El diseño separa la red, el estado, las identidades y el ciclo de vida de los controles. Los planes guardados se cifran para destinatarios de revisión y despliegue independientes.

El registro de validación incluye **cinco pruebas Terraform con proveedores simulados** y **cinco pruebas del control de planes** aprobadas. Checkov registró **103 comprobaciones aprobadas, 14 fallidas y ninguna omitida**. TFLint, Trivy, Gitleaks y las comprobaciones de scripts y workflows pasaron en el alcance documentado.

La integración AWS, OIDC, las aprobaciones alojadas en GitHub y la entrega real de los servicios siguen pendientes. Los resultados locales no equivalen a una aceptación de producción.

[Evidencia](VALIDATION.md) · [Hallazgos por regla](docs/SCAN-FINDINGS.md) · [Modelo de amenazas](docs/THREAT-MODEL.md) · [Operaciones](docs/OPERATIONS.md) · [AWS Well-Architected](docs/WELL-ARCHITECTED.md)

## Entrega y consultas comerciales

[Ficha comercial y piloto propuesto](COMMERCIAL-BRIEF.es.md) · [Comparar las soluciones AWS](https://github.com/emanuelgm1998-byte/emanuelgm1998-byte/blob/main/SOLUTIONS.es.md)

El repositorio permite evaluar una implementación de base cloud con alcance y responsabilidades definidos.

| Incluido | Por acordar y validar para producción |
| --- | --- |
| Bootstrap, raíz de entorno y módulos Terraform | Cuenta, IAM y propiedad de servicios regionales |
| Perfiles, scripts y workflows | Configuración del cliente y protecciones GitHub |
| Diagramas editables, costos y guías operativas | Integración de aplicaciones y objetivos de recuperación |
| Pruebas, evidencias y hallazgos | Resolución o aceptación de los controles pendientes |

**Ruta de evaluación:** revisar arquitectura y hallazgos → seleccionar perfil y supuestos de costo → acordar integración y aceptación → validar un despliegue autorizado.

[Ficha comercial](docs/COMMERCIAL.md) · [Guía de despliegue](docs/DEPLOYMENT.md) · [Estado de licencia](LICENSE)

El aviso de licencia no concede derechos de uso comercial ni redistribución. Los términos definitivos requieren un acuerdo aprobado por el propietario.

Para definir el piloto, [contacta a Emanuel Gonzalez Michea](https://www.linkedin.com/in/emanuel-gonzalez-michea/) con la cuenta y región destino, los responsables de red y seguridad, los requisitos de auditoría y un límite mensual de costo operativo. Licencia, implementación, precio y soporte se acuerdan por separado; el repositorio no incluye un servicio gestionado ni un SLA.

## Autor y credenciales

**Emanuel Gonzalez Michea** · [GitHub](https://github.com/emanuelgm1998-byte) · [LinkedIn](https://www.linkedin.com/in/emanuel-gonzalez-michea/)

Selecciona una insignia para verificar la credencial en Credly.

<a href="https://www.credly.com/badges/c7b45e88-75bf-41cf-9637-da95e00c4543"><img src="assets/aws-developer.png" width="126" height="126" alt="AWS Certified Developer – Associate"></a>
<a href="https://www.credly.com/badges/896d0fff-96f8-4eb8-8428-bc3d9430b7ce"><img src="assets/security-plus.png" width="126" height="126" alt="CompTIA Security+ ce Certification"></a>
