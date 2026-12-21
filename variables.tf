variable "monitoring_email" {
  description = "Email address for CloudShop infrastructure monitoring alerts"
  type        = string
  sensitive   = true
}

variable "public_access_cidr" {
  description = "IPv4 CIDR permitted to access the public Application Load Balancer"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.public_access_cidr))
    error_message = "The public access CIDR must be a valid IPv4 CIDR block."
  }
}