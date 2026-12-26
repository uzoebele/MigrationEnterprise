# MigrationEnterprise

A lab for migrating a legacy WordPress and MySQL site to AWS.

- `terraform/bootstrap` manages the shared Terraform state bucket.
- `terraform/testing`, `terraform/staging`, and `terraform/prod` define separate environments.
- `ansible/` contains server setup playbooks and EC2 inventories.

Review infrastructure changes with `terraform plan` from the relevant environment folder before applying them.

## Progress

**Last updated:** 2026-12-22
**Deadline:** 2026-12-24 (72 hours)
**Status:** Phase 3 in progress. Testing is DESTROYED to save money (rebuild with `terraform apply` in `terraform/testing`). Branch `feat/wp` has the Ansible playbook, DB 8.4 and the WordPress DB user; its PR check failed on formatting.
**Next step:** run `terraform fmt -recursive terraform`, commit and push so the check passes; then `terraform apply`, then run the playbook from WSL: `ansible-playbook -i inventory/testing/aws_ec2.yml playbook.yml`.

### Phases

- [x] **1. Foundation:** new GitHub repo, `.gitignore`, bootstrap state bucket + KMS key
- [x] **2. Testing infrastructure:** network, NAT, server + SSM, database, load balancer
- [ ] **3. Testing configuration:** Ansible installs WordPress + nginx over SSM
- [ ] **4. Data migration:** move the legacy site's database and uploaded files into testing
- [ ] **5. Staging and prod:** copy what works in testing (prod adds autoscaling)
- [ ] **6. CI/CD:** GitHub Actions with OIDC (no stored AWS keys), approval gates on staging and prod
- [ ] **7. Cutover:** switch the live site to AWS, clean up

### Decisions

- **Region:** `eu-west-2` (London).
- **One AWS account for all three environments.** Each environment is kept apart by its name prefix, network range, state file and encryption key.
- **Manual first, then automate.** Every step is run by hand first, then the same commands go into GitHub Actions.
- **No SSH.** Servers are reached through AWS Systems Manager (SSM).
- **The live database cutover is always started by a person,** never automatically on a push.
- **Run Terraform only from Windows PowerShell** so the provider files stay consistent.
- **This AWS account also holds other projects.** Only touch resources named `MigrationEnt` / `migrationent`.

### Session log

| Date | What we did | Problems / notes |
|---|---|---|
| 2026-12-21 | Tore down the old build and decided to restart from scratch. | Old build was half-applied and mixed Linux and Windows Terraform runs, which caused provider errors. |
| 2026-12-21 | New public repo, branch protection (tested: direct push blocked with GH013), bootstrap built and its state migrated to S3. Merged PR #1. | Repo is public so free-plan branch protection works; backend values are in `backend.tf` (account ID is visible). |
| 2026-12-21 | PR check pipeline (fmt + validate), made it a required check on `main`. | Merged PR #2. |
| 2026-12-22 | Testing built from 5 modules (network, security groups, ALB with HTTPS + DNS, EC2, RDS): 41 resources. HTTP→HTTPS 301 tested with curl. | Uses the existing `*.migrationent-lab.click` ACM cert and Route 53 zone. Costs ~$3–4/day while running. |

### End-of-session checklist

1. Update **Last updated**, **Status** and **Next step** above.
2. Tick off finished phases and add a row to the session log.
3. Commit and push.
