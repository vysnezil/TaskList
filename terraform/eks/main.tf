module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "tasklist-eks-vpc"
  cidr = "10.2.0.0/16"
  azs  = ["eu-north-1a", "eu-north-1b"]

  public_subnets  = ["10.2.0.0/24", "10.2.1.0/24"]
  private_subnets = ["10.2.10.0/24", "10.2.11.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  public_subnet_tags  = { "kubernetes.io/role/elb" = 1 }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = 1 }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "tasklist-eks"
  kubernetes_version = "1.37"

  endpoint_public_access                   = true
  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni    = { before_compute = true }
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    default = {
      instance_types = ["t3.small"]
      min_size       = 1
      max_size       = 3
      desired_size   = 2
    }
  }
}

resource "helm_release" "flux" {
  name             = "flux"
  repository       = "https://fluxcd-community.github.io/helm-charts"
  chart            = "flux2"
  version          = "2.20.0"
  namespace        = "flux-system"
  create_namespace = true

  values = [yamlencode({
    extraObjects = [{
      apiVersion = "v1"
      kind       = "ConfigMap"
      metadata   = { name = "cluster-vars", namespace = "flux-system" }
      data       = { NODE_PORT = "30000", SERVICE_TYPE = "LoadBalancer" }
    }]
  })]

  depends_on = [module.eks]
}

resource "helm_release" "flux_sync" {
  name       = "flux-bootstrap"
  repository = "https://fluxcd-community.github.io/helm-charts"
  chart      = "flux2-sync"
  version    = "1.16.0"
  namespace  = "flux-system"

  values = [yamlencode({
    gitRepository = { spec = { url = "https://github.com/vysnezil/TaskList", ref = { branch = "main" } } }
    kustomization = { spec = { path = "./deploy/flux/prod" } }
  })]

  depends_on = [helm_release.flux]
}
