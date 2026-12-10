# Pile des accès humains, séparée de la fondation et de l'application :
# un destroy des autres piles ne retire l'accès à personne.

resource "aws_iam_account_alias" "this" {
  account_alias = var.account_alias
}

resource "aws_iam_group" "admins" {
  name = "clouding-admins"
}

resource "aws_iam_group_policy_attachment" "admins" {
  group      = aws_iam_group.admins.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_user" "admin" {
  for_each = var.admins

  name = each.key
  # Supprime aussi les clés d'accès et MFA créées par l'utilisateur quand on le retire de la liste.
  force_destroy = true

  tags = {
    email = each.value.email
  }
}

resource "aws_iam_user_group_membership" "admin" {
  for_each = var.admins

  user   = aws_iam_user.admin[each.key].name
  groups = [aws_iam_group.admins.name]
}

resource "aws_iam_user_login_profile" "admin" {
  for_each = var.admins

  user = aws_iam_user.admin[each.key].name
  # Mot de passe initial à usage unique : changement imposé à la première connexion.
  password_reset_required = true

  lifecycle {
    ignore_changes = [password_reset_required, password_length, pgp_key]
  }
}
