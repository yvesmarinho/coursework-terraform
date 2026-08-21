resource "aws_s3_bucket" "exemplo" {
  bucket = var.bucket_name

  tags = {
    Ambiente = "treinamento"
    Modulo   = "01-fundamentos"
  }
}
