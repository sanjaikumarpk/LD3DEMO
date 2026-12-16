# RouteRide Terraform

This directory contains two independent Terraform roots:

- `bootstrap/` creates the three private S3 buckets for release artifacts, recovery, and evidence.
- `infra/` creates the VPC, networking, security group, and EC2 web server.

Neither root creates IAM roles or OIDC providers. Keep each root's Terraform state separate and protected. Reconcile any prior state backups with the live AWS inventory before planning or applying.

## Bootstrap S3 buckets

From the repository root:

```sh
terraform -chdir=infrastructure/bootstrap init
terraform -chdir=infrastructure/bootstrap fmt -check
terraform -chdir=infrastructure/bootstrap validate
terraform -chdir=infrastructure/bootstrap plan -out=buckets.tfplan
```

Review the plan and obtain approval before applying:

```sh
terraform -chdir=infrastructure/bootstrap apply buckets.tfplan
terraform -chdir=infrastructure/bootstrap output
```

## EC2 and networking

```sh
terraform -chdir=infrastructure/infra init
terraform -chdir=infrastructure/infra fmt -check
terraform -chdir=infrastructure/infra validate
terraform -chdir=infrastructure/infra plan -out=routeride.tfplan
```

Review the plan and obtain approval before applying:

```sh
terraform -chdir=infrastructure/infra apply routeride.tfplan
terraform -chdir=infrastructure/infra output
```