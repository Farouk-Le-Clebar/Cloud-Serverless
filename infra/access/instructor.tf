# Accès du prof (sujet §1.3, C01 §4.3) : lecture seule sur les ressources et la facturation.
# Console uniquement, aucune clé d'accès. Le mot de passe initial est chiffré avec sa clé
# PGP publique (keys/<nom>.gpg) : seul le prof peut le lire, et il n'est jamais en clair
# dans l'état Terraform.

resource "aws_iam_group" "instructor" {
  name = "clouding-instructor"
}

resource "aws_iam_group_policy_attachment" "instructor" {
  for_each = toset([
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AWSBillingReadOnlyAccess",
    # Sans ce droit, il ne pourrait pas changer le mot de passe initial imposé à la première connexion.
    "arn:aws:iam::aws:policy/IAMUserChangePassword",
  ])

  group      = aws_iam_group.instructor.name
  policy_arn = each.value
}

resource "aws_iam_user" "instructor" {
  name          = var.instructor.name
  force_destroy = true

  tags = {
    email = var.instructor.email
  }
}

resource "aws_iam_user_group_membership" "instructor" {
  user   = aws_iam_user.instructor.name
  groups = [aws_iam_group.instructor.name]
}

resource "aws_iam_user_login_profile" "instructor" {
  user                    = aws_iam_user.instructor.name
  pgp_key                 = filebase64("${path.module}/keys/${var.instructor.name}.gpg")
  password_reset_required = true

  lifecycle {
    ignore_changes = [password_reset_required, password_length, pgp_key]
  }
}
