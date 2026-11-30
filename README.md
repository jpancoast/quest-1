
# The main task
* Quest Version: 1.3.0

## The chosen solution
* AWS.  It's what I know the best
* ECS cluster & task.  I wanted to learn more about ECS.  Depending on amount of traffic Lambda may be a better solution.
* OpenTofu instead of terraform (following text will still refer to "the terraform", I just used the tofu cli instead of terraform cli)
* URL: `http(s)://quest.jpancoast.dev/`

## Other possible solutions:
* Running the container as a Lambda or cloud provider equivalent in Azure or GCP.
* Running the container in a kubernetes cluster

## Git Structure
I moved all the app related code into an app subdirectory to make the repo cleaner.

## Github Workflow
I have been working on a github action workflow for another project that scans the container for vulnerabilities before pushing to the repository and also provides a [build report](https://github.com/jpancoast/quest-1/actions/runs/46308231640/attempts/1#summary-141488422500) and I decided to use it here.


## The Terraform 
I like to break my terraform into logical chunks.  I created 3 sets, all run & applied locally.  `network` creates the VPC & subnets.  `security` creates the necessary security groups.  `service` creates the ECS cluster, task, ALB, etc.

One of the reasons I do this is to help minimize the chance of impacting critical resources accidentally.  Once the network is created that terraform will rarely have to be run again, while the service Terraform may have to be run multiple times a week.  Don't run unnecessary terraform when you can avoid it.

To speed things up I used a few of the community modules.

## NOTES:
* With the exception of the github workflow, everything for AWS was coded the old fashioned way (no AI)
* There is a script in the `tests` subdirectory, `test_urls.sh` which runs curl against all of the URL's
* I will continue to host `quest.jpancoast.dev` until no longer needed.

# Stage Proof

[https://quest.jpancoast.dev/](https://quest.jpancoast.dev/): 
![/](PROOF/quest.jpancoast.dev.png)

[https://quest.jpancoast.dev/aws](https://quest.jpancoast.dev/aws):
![/aws](PROOF/quest.jpancoast.dev:aws.png)

[https://quest.jpancoast.dev/docker](https://quest.jpancoast.dev/docker):
![/docker](PROOF/quest.jpancoast.dev:docker.png)

[https://quest.jpancoast.dev/loadbalanced](https://quest.jpancoast.dev/loadbalanced):
![/loadbalanced](PROOF/quest.jpancoast.dev:loadbalanced.png)

[https://quest.jpancoast.dev/tls](https://quest.jpancoast.dev/tls):
![/tls](PROOF/quest.jpancoast.dev:tls.png)

[https://quest.jpancoast.dev/secret_word](https://quest.jpancoast.dev/secret_word):
![/secret_word](PROOF/quest.jpancoast.dev:secret_word.png)

`tests/test_urls.sh output`:
![tests/test_urls.sh output](PROOF/quest.jpancoast.dev.test.shell.script.png)

# The Experiments
* [Use Claude to decompile the 001 binary](decompile-attempt)
    * Claude was unable to de-compile the binary or read it in any way to get the secret word, however it did devise a way to trick the container running in a local docker to think it was running in aws.
    * `cd de-compile-attempt/` & run `./run_fake_aws.sh`
    * All prompts used are saved in that directory and Claude generated the README.md

* [Use Claude to convert the AWS terraform to GCP](iac/gcp/)
    * This is incomplete.  I had it write the network terraform for GCP but haven't had a chance to test it yet.  I may work on this more as time becomes available, along with an Azure solution.  I really wanted to see what type of code Claude would generate.

# Given more time, I would improve (no particular order):
* Configure a WAF for the ALB
* Implement a similar solution in GCP & Azure for learning purposes
* If this was going to continue to be a very low traffic service, I'd probably convert it to a lambda.  I chose ECS for this quest because it's something I wanted to learn a little bit
* Configure autoscaling & blue / green or canary deployments
* Container would go into ECR or cloud providers relevant container registry.
* Terraform would be executed by spacelift or something similar
* When a new container is built it automatically gets deployed.  I would evaluate another CI / CD tool to do the actual container deployment.  Terraform is not the best solution for deploying containers or maintaining services
* Add logging, metrics, & alerting
* Create a specific health check endpoint, right now it just uses `/docker` and expects a 200