# Infraestructura de CloudLink (Hito 3)

Infraestructura en AWS definida con Terraform. Prepara un servidor con Docker; el despliegue de la aplicación corresponde al Hito 4.

## Qué se crea

| Capa | Módulo | Recursos |
|---|---|---|
| Red | `modules/network` | VPC, subred pública y privada, tablas de rutas, puerta de enlace y grupo de seguridad |
| Cómputo | `modules/compute` | Instancia Ubuntu 24.04 con Docker y Compose, y su rol de IAM |
| Persistencia | `modules/storage` | Disco EBS cifrado para los datos de Docker, independiente de la instancia |
| Estado | `bootstrap` | Bucket S3 versionado, cifrado y sin acceso público |

## Decisiones

- **Región:** `eu-north-1` (Estocolmo), dentro de la Unión Europea. Es la que permite la política de la cuenta, y el código rechaza regiones de fuera de la UE.
- **Mínimo privilegio en red:** solo entra tráfico HTTP (puerto 80) y solo sale HTTP y HTTPS.
- **Sin SSH:** la administración se hace con AWS Session Manager, sin puerto 22 abierto ni claves que custodiar.
- **Subred privada:** no tiene ruta a Internet. Queda reservada para una futura base de datos gestionada; ahora no aloja recursos.
- **Estado remoto:** en S3, con bloqueo nativo (`use_lockfile`) para impedir dos ejecuciones simultáneas.
- **Secretos:** las credenciales de AWS están fuera del repositorio. Git excluye `*.tfvars`, `backend.hcl` y los archivos de estado.

## Uso

Requiere Terraform 1.11 o superior y AWS CLI configurado. Los comandos parten de `infra/terraform`.

**1. Crear el bucket de estado (una sola vez)**

```powershell
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
```

**2. Configurar el estado remoto:** copiar `backend.hcl.example` a `backend.hcl` y poner el nombre del bucket mostrado.

```powershell
terraform init "-backend-config=backend.hcl"
```

**3. Crear la infraestructura**

```powershell
terraform plan
terraform apply
```

**4. Destruirla al terminar**

```powershell
terraform destroy
```

`destroy` borra también el disco de datos. El bucket de estado se conserva, con un coste insignificante.

## Experimento: patrón *Reconciler*

Terraform compara el estado deseado (el código) con el real (AWS) y corrige las diferencias. El experimento, realizado el 9 de diciembre de 2026, añade a mano una regla al grupo de seguridad. En las evidencias se ocultan las direcciones IP y el número de cuenta.

### 1. Estado deseado

`terraform apply` crea la infraestructura:

```text
Apply complete! Resources: 15 added, 0 changed, 0 destroyed.

Outputs:

connect_command = "aws ssm start-session --region eu-north-1 --target i-00906eddb44a3514e"
instance_id = "i-00906eddb44a3514e"
public_ip = "X.X.X.X"
security_group_id = "sg-01af64cd996235d7c"
```

El grupo de seguridad solo admite HTTP:

![Reglas de entrada tras el apply: solo HTTP](img/1-tras-apply.png)

### 2. Inducción de la deriva

En la consola de AWS se añade una regla que no está en el código: tipo **SSH** (puerto 22) y origen **My IP**.

La captura muestra el editor de reglas justo antes de guardar el cambio:

![Editor de reglas de entrada con HTTP y la nueva regla SSH](img/2-cambio-manual.png)

### 3. Observación

`terraform plan` detecta la regla sobrante y propone eliminarla:

```text
  # module.network.aws_security_group.app will be updated in-place
  ~ resource "aws_security_group" "app" {
        id                     = "sg-01af64cd996235d7c"
      ~ ingress                = [
          - {
              - cidr_blocks      = [
                  - "X.X.X.X/32",
                ]
              - from_port        = 22
              - ipv6_cidr_blocks = []
              - prefix_list_ids  = []
              - protocol         = "tcp"
              - security_groups  = []
              - self             = false
              - to_port          = 22
                # (1 unchanged attribute hidden)
            },
            # (1 unchanged element hidden)
        ]
        name                   = "cloudlink-app"
        tags                   = {
            "Name" = "cloudlink-app"
        }
        # (9 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

### 4. Reconciliación

`terraform apply` elimina la regla:

```text
Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

![Reglas de entrada tras la reconciliación: solo HTTP](img/3-tras-reconciliar.png)

Un nuevo `terraform plan` confirma que el estado real vuelve a coincidir con el código:

```text
No changes. Your infrastructure matches the configuration.
```

## Verificación de apagado

`terraform destroy` elimina toda la infraestructura:

```text
Plan: 0 to add, 0 to change, 15 to destroy.

Destroy complete! Resources: 15 destroyed.
```

Después, `terraform state list` no muestra ningún recurso y la instancia figura como *Terminated* en la consola:

![Lista de instancias de EC2: la única instancia está terminada](img/4-tras-destroy.png)

Solo se conserva el bucket de estado, necesario para el Hito 4.
