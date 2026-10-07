variable "name" {
  description = "Préfixe des ressources (VPC, cluster)."
  type        = string
  default     = "mastercode"
}

variable "kubernetes_version" {
  description = "Version de Kubernetes du cluster EKS (même version que minikube)."
  type        = string
  default     = "1.37"
}

variable "admin_cidrs" {
  description = "CIDR autorisés à joindre l'API Kubernetes. Vide = l'IP publique actuelle de la machine qui lance Terraform."
  type        = list(string)
  default     = []
}

variable "node_instance_types" {
  description = "Types d'instance spot acceptés (8 Go de RAM), plusieurs pour trouver de la capacité."
  type        = list(string)
  default     = ["t3.large", "t3a.large", "m5.large"]
}

variable "use_domain" {
  description = "true = mode domaine (stack dns/ appliquée, external-dns). false = mode sans domaine : l'app est servie par l'adresse de l'ALB, en HTTP."
  type        = bool
  default     = false
}
