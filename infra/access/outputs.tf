output "console_url" {
  description = "URL de connexion à la console pour les utilisateurs IAM"
  value       = "https://${aws_iam_account_alias.this.account_alias}.signin.aws.amazon.com/console"
}

output "initial_passwords" {
  description = "Mots de passe initiaux, à transmettre par un canal privé ; changés à la première connexion"
  value       = { for name, profile in aws_iam_user_login_profile.admin : name => profile.password }
  sensitive   = true
}

output "github_deployer_role_arn" {
  description = "ARN du rôle assumé par GitHub Actions (OIDC) pour déployer les piles"
  value       = aws_iam_role.github_deployer.arn
}

output "github_oidc_provider_arn" {
  description = "ARN du fournisseur d'identité OIDC GitHub Actions"
  value       = aws_iam_openid_connect_provider.github.arn
}

output "instructor_encrypted_password" {
  description = "Mot de passe initial du prof, chiffré avec sa clé PGP (base64) : base64 -d | gpg --decrypt"
  value       = aws_iam_user_login_profile.instructor.encrypted_password
}

output "instructor_pgp_fingerprint" {
  description = "Empreinte de la clé PGP utilisée pour chiffrer le mot de passe du prof"
  value       = aws_iam_user_login_profile.instructor.key_fingerprint
}
