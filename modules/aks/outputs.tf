output "aks_id" {
  description = "The ID of the AKS cluster"
  value       = module.aks.resource_id
}

output "aks_name" {
  description = "The name of the AKS cluster"
  value       = module.aks.name
}

output "kube_config" {
  description = "The kubeconfig for the AKS cluster"
  value       = module.aks.kube_config
  sensitive   = true
}
