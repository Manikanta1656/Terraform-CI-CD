variable "address_space" {
  description = "The address space that is used for the virtual network."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0
    error_message = "At least one address space must be specified."
  }
}

variable "location" {
  description = "The Azure Region where the Virtual Network should exist."
  type        = string
}

variable "resource_group_name" {
  description = "Provide the name of the Resource Group where the VNet will be created."
  type        = string
}

variable "vnet_name" {
  description = "The name of the Virtual Network."
  type        = string

  validation {
    condition     = length(var.vnet_name) <= 64 && length(var.vnet_name) >= 1
    error_message = "Virtual network name must be between 1 and 64 characters."
  }
}

variable "tags" {
  description = "The tags to be applied to the resources."
  type        = map(string)
}

