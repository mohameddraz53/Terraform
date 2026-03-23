provider "aws" {
  region = "eu-west-2"
}

# -----------------------------
# VARIABLES
# -----------------------------
variable "bucket_name" {
  description = "Unique S3 bucket name"
  type        = string
}

# -----------------------------
# S3 BUCKET
# -----------------------------
resource "aws_s3_bucket" "website_bucket" {
  bucket = var.bucket_name

  tags = {
    Name = "Static Website Bucket"
  }
}

# -----------------------------
# OWNERSHIP CONTROLS
# -----------------------------
resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.website_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# -----------------------------
# PUBLIC ACCESS BLOCK (DISABLED)
# -----------------------------
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.website_bucket.id

  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

# -----------------------------
# BUCKET POLICY (PUBLIC READ)
# -----------------------------
resource "aws_s3_bucket_policy" "public_policy" {
  bucket = aws_s3_bucket.website_bucket.id

  depends_on = [aws_s3_bucket_public_access_block.public_access]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website_bucket.arn}/*"
      }
    ]
  })
}

# -----------------------------
# STATIC WEBSITE CONFIGURATION
# -----------------------------
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }
}

# -----------------------------
# UPLOAD WEBSITE FILES
# -----------------------------
resource "aws_s3_object" "website_files" {
  for_each = fileset("./website", "**")

  bucket = aws_s3_bucket.website_bucket.id
  key    = each.value
  source = "./website/${each.value}"

  acl          = "public-read"
  content_type = lookup(
    {
      html = "text/html"
      css  = "text/css"
      js   = "application/javascript"
      png  = "image/png"
      jpg  = "image/jpeg"
      jpeg = "image/jpeg"
    },
    element(split(".", each.value), length(split(".", each.value)) - 1),
    "application/octet-stream"
  )
}

# -----------------------------
# OUTPUT WEBSITE URL
# -----------------------------
output "website_url" {
  value = "http://${aws_s3_bucket.website_bucket.bucket}.s3-website-eu-west-2.amazonaws.com"
}