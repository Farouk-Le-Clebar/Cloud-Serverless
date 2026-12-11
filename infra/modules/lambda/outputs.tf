output "function_name" {
  description = "Function name"
  value       = aws_lambda_function.this.function_name
}

output "function_arn" {
  description = "Function ARN"
  value       = aws_lambda_function.this.arn
}

output "invoke_arn" {
  description = "Invoke ARN, used by API Gateway for the integration"
  value       = aws_lambda_function.this.invoke_arn
}

output "role_name" {
  description = "Execution role name, for attaching extra permissions"
  value       = aws_iam_role.this.name
}

output "role_arn" {
  description = "Execution role ARN"
  value       = aws_iam_role.this.arn
}

output "log_group_name" {
  description = "The function's CloudWatch log group"
  value       = aws_cloudwatch_log_group.this.name
}
