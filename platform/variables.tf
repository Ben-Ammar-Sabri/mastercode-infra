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
  description = "Types d'instance des nœuds (8 Go de RAM). Plan gratuit d'AWS : seuls les types « free-tier-eligible » sont acceptés (m7i-flex.large est le seul à 8 Go)."
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_capacity_type" {
  description = "SPOT (moins cher) ou ON_DEMAND (si pas de capacité spot)."
  type        = string
  default     = "SPOT"
}

variable "use_domain" {
  description = "true = mode domaine (stack dns/ appliquée, external-dns). false = mode sans domaine : l'app est servie par l'adresse de l'ALB, en HTTP."
  type        = bool
  default     = false
}
