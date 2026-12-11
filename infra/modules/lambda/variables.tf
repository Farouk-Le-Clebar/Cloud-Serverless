variable "name" {
  type        = string
  description = "Full function name, formatted as clouding-<env>-<name>"
}

variable "source_dir" {
  type        = string
  description = "Directory containing the function code, zipped on every plan"
}

variable "handler" {
  type        = string
  default     = "index.handler"
  description = "Entry point: file name, then exported function"
}

variable "runtime" {
  type        = string
  default     = "nodejs22.x"
  description = "Runtime Lambda"
}

variable "memory_size" {
  type        = number
  default     = 256
  description = "Memory in MB"
}

variable "timeout" {
  type        = number
  default     = 10
  description = "Maximum duration of one execution, in seconds"
}

variable "log_retention_days" {
  type        = number
  default     = 14
  description = "How long CloudWatch logs are kept, in days"
}

variable "environment" {
  type        = map(string)
  default     = {}
  description = "Function environment variables (never put a secret in plain text: pass the secret's identifier instead)"
}

variable "extra_policy_jsons" {
  type        = list(string)
  default     = []
  description = "Additional IAM policies (JSON) specific to this function; added on top of the base permissions (logs, X-Ray)"
}
