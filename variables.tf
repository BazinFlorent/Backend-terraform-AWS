variable "name_prefix" {
  description = "Préfixe de nommage (ex: mycompany, acme, etc.)"
  type        = string
}

variable "bucket_name" {
  description = "Nom exact du bucket (doit être globalement unique). Laisse vide pour auto-nommage basé sur prefix + account + region."
  type        = string
  default     = ""
}

variable "dynamodb_table_name" {
  description = "Nom de la table DynamoDB pour le lock Terraform"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags communs"
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  type    = string
  default = "eu-west-3"
}