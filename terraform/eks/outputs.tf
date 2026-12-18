output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region eu-north-1 --name ${module.eks.cluster_name}"
}
