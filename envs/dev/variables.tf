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