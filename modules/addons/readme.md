# addons module

This Terraform module installs common EKS addons using **Helm + IRSA**.  
It supports the following addons:

- AWS Load Balancer Controller  
- Cluster Autoscaler  
- EBS CSI Driver  
- Metrics Server  
- ExternalDNS  

All addons are deployed using IRSA-enabled IAM roles created inside the module.

---

## ## Inputs

| Variable | Description | Required |
|---------|-------------|----------|
| `cluster_name` | EKS cluster name | Yes |
| `cluster_endpoint` | EKS API endpoint | Yes |
| `cluster_certificate_authority_data` | Cluster CA (base64) | Yes |
| `oidc_provider_arn` | IAM OIDC provider ARN | Yes |
| `oidc_url` | EKS OIDC issuer URL | Yes |
| `region` | AWS Region for Helm charts | Yes |
| `*_enabled` | Enable/disable each addon | No |
| `*_extra_values` | Extra Helm values override | No |

---

## ## Outputs

| Output | Description |
|--------|-------------|
| `alb_role_arn` | IRSA role ARN for ALB Controller |
| `autoscaler_role_arn` | IRSA role ARN for Cluster Autoscaler |
| `ebs_role_arn` | IRSA role ARN for EBS CSI |
| `externaldns_role_arn` | IRSA role ARN for ExternalDNS |

---

## ## Usage Example (from envs/prod/main.tf)

```hcl
module "addons" {
  source = "../../modules/addons"

  cluster_name                       = module.eks.cluster_name
  cluster_endpoint                   = module.eks.cluster_endpoint
  cluster_certificate_authority_data = module.eks.cluster_certificate_authority_data
  oidc_provider_arn                  = module.eks.oidc_provider_arn
  oidc_url                           = module.eks.cluster_oidc_issuer_url
  region                             = var.region
}
