output "tfstate_bucket" {
  description = "Bucket S3 du state Terraform (à reporter dans les blocs backend)."
  value       = aws_s3_bucket.tfstate.bucket
}
