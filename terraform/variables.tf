variable "region"        { default = "ap-south-1" }
variable "project"       { default = "devops-lab" }
variable "instance_type" { default = "t3.micro" }
variable "vpc_cidr"      { default = "10.0.0.0/16" }
variable "min_size"      { default = 2 }
variable "max_size"      { default = 4 }
variable "desired_size"  { default = 2 }
