### Check out my article on "TLS Certificates Explained: Create, Sign, and Configure on EC2"
https://medium.com/@kennyangjy/

<img src="./images/TLS-EC2.jpg"  width="100%" height="100%">

---
> *Caution:* Cost will be involved in creating these resources. For more information, do visit the relavent resource pricing pages as it differs from region to region.
- https://aws.amazon.com/ec2/pricing/
---

### To provision the resources in this repository:
1. `git clone https://github.com/Kenny-AngJY/TLS-certificates-explained.git`
2. `cd TLS-certificates-explained/terraform`
3. `terraform init`
4. `terraform plan`
<br>There should be 36 resources to be created.
<br> If you want to create a HTTPS listener, set the `create_https_listener` variable to `true` and set the `certificate_arn` variable to the ACM certificate's ARN. This adds 1 more resource.
5. `terraform apply`
<br>As no backend is defined, the default backend will be local. 
<br>Do wait for 5 minutes for the resources to be provisioned.

### Clean-up
1. `terraform destroy`


### tflint commands
```bash
cd ./terraform
tflint --init
tflint --recursive --format compact --minimum-failure-severity=warning
```