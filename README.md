# NexoTerraform

Infraestructura como código para el taller DevOps de NexoOrders. Terraform administra los repositorios ECR, la red y el clúster EKS. El estado remoto se guarda en S3.

## Arquitectura

```mermaid
flowchart LR
  subgraph github["GitHub"]
    apiRepo["Repositorio NexoAPI"]
    uiRepo["Repositorio NexoUI"]
    tfRepo["Repositorio NexoTerraform"]

    apiRepo --> apiBuild["CI: build y publicación"]
    uiRepo --> uiBuild["CI: build y publicación"]
    tfRepo --> tfActions["Actions: plan y apply"]
  end

  subgraph aws["AWS — us-east-1"]
    apiRole["Rol OIDC publicador API"]
    uiRole["Rol OIDC publicador UI"]
    tfRole["Rol OIDC de Terraform"]

    ecrApi[("ECR: nexo-api")]
    ecrUi[("ECR: nexo-ui")]
    state[("S3: nexoterraform-state")]

    subgraph vpc["VPC 10.20.0.0/16 — dos zonas"]
      igw["Internet Gateway"]
      nat["Un NAT Gateway"]

      subgraph publicA["Subred pública — AZ A"]
        pubA["Recursos públicos"]
        alb["ALB — futuro"]
      end

      subgraph publicB["Subred pública — AZ B"]
        pubB["Recursos públicos"]
      end

      subgraph privateA["Subred privada — AZ A"]
        nodeA["Nodo EKS t3.medium"]
        apiPod["Pods API — futuro"]
      end

      subgraph privateB["Subred privada — AZ B"]
        nodeB["Nodo EKS t3.medium"]
        uiPod["Pods UI — futuro"]
      end

      pubA --> nat
      nat --> igw
      igw --> pubA
      igw --> pubB
    end

    eks["EKS control plane<br/>endpoint público habilitado"]
    lbController["AWS Load Balancer Controller — futuro"]
    services["Ingress y Services — futuro"]
  end

  apiBuild -->|OIDC| apiRole
  uiBuild -->|OIDC| uiRole
  apiRole --> ecrApi
  uiRole --> ecrUi

  tfActions -->|OIDC| tfRole
  tfRole --> state
  tfRole --> ecrApi
  tfRole --> ecrUi
  tfRole --> vpc
  tfRole --> eks

  eks --- nodeA
  eks --- nodeB
  nodeA --> apiPod
  nodeB --> uiPod

  nodeA -->|Descarga de imágenes| nat
  nodeB -->|Descarga de imágenes| nat
  igw --> ecrApi
  igw --> ecrUi

  internet["Usuarios de la aplicación"] --> alb
  alb --> lbController
  lbController --> services
  services --> apiPod
  services --> uiPod

  richard["Usuario IAM richard"] -->|kubectl| eks

  classDef existente fill:#166534,stroke:#052e16,color:#ffffff,font-weight:bold;
  classDef porAplicar fill:#1e3a8a,stroke:#172554,color:#ffffff,stroke-dasharray:6 3,font-weight:bold;
  classDef futuro fill:#374151,stroke:#111827,color:#ffffff,stroke-dasharray:3 3,font-weight:bold;

  class ecrApi,ecrUi,state existente;
  class apiRole,uiRole,tfRole,vpc,igw,nat,eks,nodeA,nodeB porAplicar;
  class alb,apiPod,uiPod,lbController,services futuro;
```

**Estado del taller:** ECR, sus imágenes y el bucket de estado ya existen. La VPC, el NAT, EKS y sus dos nodos están configurados en Terraform, pendientes de `apply`. El ALB, el controlador de balanceo y los recursos de Kubernetes para la API/UI son pasos posteriores.

El NAT único reduce costos, pero concentra la salida a Internet en una sola zona. Los nodos privados usarán ese NAT para descargar imágenes de ECR.

## Terraform

Módulos fijados en `vpc.tf` y `eks.tf`. El workflow de plan valida la configuración; el workflow manual de apply crea o actualiza los recursos. El bucket S3 del backend se creó fuera de Terraform y no se elimina con `terraform destroy`.

Antes de terminar el taller, vacía los repositorios ECR: las imágenes existentes pueden impedir su destrucción, ya que `force_delete` no está habilitado.