# AWS Infrastructure Provisioning using Terraform and Ansible

A hands-on AWS DevOps project that provisions four EC2 worker nodes from an existing EC2 controller using Terraform and deploys a static website through Ansible. The controller serves both purposes.

## Architecture

```mermaid
flowchart TD
  C[EC2 controller: Terraform + Ansible]
  C --> A[Amazon Linux group]
  C --> B[Ubuntu group]
  A --> A1[workernode1 / httpd]
  A --> A2[workernode2 / httpd]
  B --> B1[workernode3 / apache2]
  B --> B2[workernode4 / apache2]
```

## Original infrastructure configuration

Region: `us-east-1` (N. Virginia). Controller launched separately. All four workers use EC2 key pair `N.Virginia`.

| Worker | OS group | Instance type | AMI | Web server |
|---|---|---|---|---|
| workernode1 | Amazon Linux | t3.micro | ami-000d209a4fc9822c4 | httpd |
| workernode2 | Amazon Linux | t3.micro | ami-000d209a4fc9822c4 | httpd |
| workernode3 | Ubuntu | c7i-flex.large | ami-02fffd5f990bcc920 | apache2 |
| workernode4 | Ubuntu | c7i-flex.large | ami-02fffd5f990bcc920 | apache2 |

## Repository files

- `main.tf`: original Terraform infrastructure configuration.
- `main.yml`: original Ansible playbook, including copying `/tmp/index.html` to `/var/www/html/`.
- `inventory.ini.example`: original inventory values as an example; copy and update for a new deployment.
- `index.html`: replacement sample static website (the original HTML source was not supplied).
- `.gitignore`: excludes private keys, live inventory, Terraform state and local secrets.
- `screenshots/`: screenshots from the original project documentation, not a fresh run of this repository.

## Prerequisites and cost precautions

An AWS account, an existing EC2 controller with Terraform, Ansible and Git installed, AWS credentials available through an appropriate IAM role, a usable `N.Virginia` EC2 key pair in `us-east-1`, and a default VPC/subnet setup. The Terraform configuration does not explicitly manage networking or security groups; configure the actual security group used by the workers to allow TCP 22 from the controller and TCP 80 from the controller and your browser IP. Restrict controller SSH to your own IP. Ensure workers have internet access for package installation. If the default VPC is missing, this unchanged configuration may fail.

**Cost warning:** The original Ubuntu workers use `c7i-flex.large`, not `t3.micro`. This configuration is not guaranteed to be free. Check your account's credits, eligible instance types and pricing before launching. For a lower-cost lab, consider changing both Ubuntu instance types to `t3.micro` if the selected AMI is compatible and that type is eligible on your account. Confirm the AMIs are still available and match the intended OS in `us-east-1`. Do not leave resources running unnecessarily.

## Deployment

Run from the controller after copying or cloning this repository:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Find the new worker private IP addresses in the EC2 console. Prepare the inventory:

```bash
cp inventory.ini.example inventory.ini
vi inventory.ini
```

Replace all IP addresses with the current workers' private IPs. The original inventory lists four differently named PEM files, but Terraform attaches the same EC2 key pair to all four instances. Each configured private key must match that attached key pair; different filenames do not imply different key pairs. If using a single matching key on the controller, set all four paths to that file. Keep the files private (`chmod 400` on the key files). Never commit them.

```bash
cp index.html /tmp/index.html
ansible -i inventory.ini all -m ping
ansible-playbook -i inventory.ini main.yml --syntax-check
ansible-playbook -i inventory.ini main.yml
ansible -i inventory.ini all -m uri -a 'url=http://localhost status_code=200'
```

Accept SSH host keys only after verifying fingerprints. If your own original website is available, replace the sample `index.html` before copying it. The playbook preserves the original `yum` task; if the Amazon Linux AMI uses DNF and your Ansible version requires it, switch that module to `ansible.builtin.dnf`. On successful deployment, open each worker's public IP (if assigned and reachable) in your browser over HTTP. Otherwise test through the controller on private IPs.

## Cleanup

```bash
terraform destroy
```

Run cleanup on the controller before terminating it. Manually terminate the separately launched controller when finished and check for leftover resources and charges.

## Project screenshots

The images below document the original implementation. They may show older IPs or configuration details. Review them for sensitive information before making the repository public.

### Terraform installation

![Terraform installation](screenshots/01-terraform-installation.png)

### Terraform main.tf configuration

![Terraform main.tf configuration](screenshots/02-terraform-main-tf.png)

### Terraform apply

![Terraform apply](screenshots/03-terraform-apply.png)

### Ansible installation

![Ansible installation](screenshots/04-ansible-installation.png)

### Ansible inventory

![Ansible inventory](screenshots/05-ansible-inventory.png)

### Ansible connectivity

![Ansible connectivity](screenshots/06-ansible-connectivity.png)

### Ansible playbook

![Ansible playbook](screenshots/07-ansible-playbook.png)

### Ansible deployment

![Ansible deployment](screenshots/08-ansible-deployment.png)

### Amazon Linux website

![Amazon Linux website](screenshots/09-amazon-linux-website.png)

### Ubuntu website

![Ubuntu website](screenshots/10-ubuntu-website.png)

## Scope and validation

This is Apache HTTP Server static website deployment, not Oracle WebLogic Server. The supplied Terraform and Ansible code is preserved; the editor trailing `~` is omitted. The YAML was parsed locally, but no new AWS deployment was performed and AMI availability was not verified.
