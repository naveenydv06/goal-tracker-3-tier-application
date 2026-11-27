resource "aws_ecrpublic_repository" "this" {
  repository_name = var.repository_name

  catalog_data {
    description = var.repository_description
  }

  tags = var.tags
}