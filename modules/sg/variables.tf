variable "vpc_id" {
  description = "VPC ID where the security groups are created"
  type        = string
}


variable "app_port" {
  description = "Port the backend EC2 application listens on"
  type        = number
  default     = 80
}

variable "https" {
  type        = number
  description = "port number for alb https"
  default     = 443
}

variable "http" {
  type        = number
  description = "port number for alb http"
  default     = 80
}