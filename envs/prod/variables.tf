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
  default     = true
}

variable "enable_s3_endpoint" {
  type        = bool
  default     = true
  description = "Create the S3 gateway endpoint"
}



variable "app_port" {
  description = "Port the backend EC2 application listens on"
  type        = number
  default     = 80
}

variable "https" {
  type        = number
  description = "port number for alb https"
}

variable "http" {
  type        = number
  description = "port number for alb http"
}