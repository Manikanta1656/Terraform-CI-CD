variable "location" {
  description = "The location where resources will be created"
  type        = string
}
variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
}
variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}