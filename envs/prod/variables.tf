variable "vpccidr" {
  type = string
}


variable "az" {
  type = list(string)
}
variable "publicsubnet" {
  type = list(string)
}


variable "privatesubnet" {
  type = list(string)
}

variable "single_nat" {
  type        = bool
  description = "true = one NAT for all AZs (dev), false = one NAT per AZ (prod)"
  default     = false
}

variable "enable_s3_endpoint" {
  type        = bool
  default     = true
  description = "hb"
}