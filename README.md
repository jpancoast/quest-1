
# The main task
* Quest Version: 1.3.0
* Solution URL: [https://quest.jpancoast.dev/](https://quest.jpancoast.dev/) (rest of the links are below, to each endpoint)
* Github Repository: https://github.com/jpancoast/quest-1

## The chosen solution
* Using github actions to build the container and push it to docker hub.  I was working on the shared workflow for another personal learning project and used it here
* AWS.  It's what I know the best, and I already had a cert issued for the `jpancoast.dev` domain configured in us-east-1 of my AWS account
* Created a new VPC solely for this quest.  It doesn't cost me anything and keeps this quest somewhat separated from the other stuff I have running in my AWS account()
* ECS cluster & task.  I wanted to learn more about ECS.  Depending on amount of traffic and / or DR requirements Lambda may be a better, and possibly cheaper, solution.
* OpenTofu instead of terraform (following text will still refer to "the terraform", I just used the tofu cli instead of terraform cli)

## Other possible solutions:
* Running the container as a Lambda or cloud provider equivalent in Azure or GCP.
    * I may still do this, but I chose ECS because I wanted to learn more about it.
* Running the container in a kubernetes cluster
    * Kubernetes is overkill for a single container.  Why create a whole cluster that will incur costs when there's a much simpler solution of using the AWS provided services.
* Creating an EC2 instance, installing docker onto it, and using it to run the container.
    * Relatively speaking this is a complicated solution and for something so simple it's just not worth the effort.

## Git Structure
I moved all the app related code into an `app/` subdirectory to make the repo cleaner:
```
tree
.
├── app
│   ├── <The original app code and some scripts to test the build, along with the Dockerfile>
├── CLAUDE.md
├── decompile-attempt
│   ├── <run the container and fake it to think it's running in AWS>
├── iac
│   ├── aws
│   │   ├── network
│   │   │   ├── <terraform to create VPC & subnets>
│   │   ├── security
│   │   │   ├── <terraform to create security groups>
│   │   └── service
│   │       ├── <terraform to create ECS cluster, ALB, and deploy the container>
│   └── gcp
│       ├── network
│       │   ├── <Network TF for GCP, yet to be tested>
│       └── PROJECT.md
├── PROOF
│   ├── <Images of Proof of completion>
├── QUEST-README.md
├── README.md
└── tests
    └── test_urls.sh
```

## Github Workflow
I have been working on a github action workflow for another project that scans the container for vulnerabilities before pushing to the repository and also provides a [build report](https://github.com/jpancoast/quest-1/actions/runs/46308231640/attempts/1#summary-141488422500) and I decided to use it here.

## The Terraform 
I like to break my terraform into logical chunks.  I created 3 sets, all run & applied locally.  `network` creates the VPC & subnets.  `security` creates the necessary security groups.  `service` creates the ECS cluster, task, ALB, etc.

One of the reasons I do this is to help minimize the chance of impacting critical resources accidentally.  Once the network is created that terraform will rarely have to be run again, while the service Terraform may have to be run multiple times a week.  Don't run unnecessary terraform when you can avoid it.

To speed things up I used a few of the community modules.

## NOTES:
* This is not as formal as I would be when presenting to a client.  "I wanted to learn more about ECS" isn't a good reason to give a client for picking a certain solution, but I wanted to provide a bit of info to the evaluators so you can get a sense of me.
* With the exception of the github workflow, everything for AWS was coded the old fashioned way (no AI).  The experiments used Claude.
* There is a script in the `tests` subdirectory, `test_urls.sh` which runs curl against all of the URL's
* I will continue to host [https://quest.jpancoast.dev/](https://quest.jpancoast.dev/) until no longer needed.
* I wasn't completely successful but I did try to keep the company name out of the code to prevent people from finding my repo in a search (hence the repo name of `quest-1`)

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

# Experiments
* [Use Claude to decompile the 001 binary](decompile-attempt)
    * Claude was unable to de-compile the binary or read it in any way to get the secret word because garble was used to obfuscate the binary.  However it did devise a way to trick the container running in a local docker to think it was running in aws, details in [the README](./decompile-attempt/README.md)
    * `cd de-compile-attempt/` & run `./run_fake_aws.sh`
    * All prompts used are saved in that directory and Claude generated the README.md

* [Use Claude to convert the AWS terraform to GCP](iac/gcp/)
    * This is incomplete.  I had it write the network terraform for GCP but haven't had a chance to test it yet.  I may work on this more as time becomes available, along with an Azure solution.  I really wanted to see what type of code Claude would generate.

# Given more time, I would improve (no particular order):
* Configure a WAF for the ALB
* Implement a similar solution in GCP & Azure for learning purposes
* If this was going to continue to be a very low traffic service, I'd probably convert it to a lambda.  I chose ECS for this quest because it's something I wanted to learn a little bit
* Configure autoscaling & blue / green or canary deployments
* Container would go into cloud providers relevant container registry.  The cloud providers registry is much less likely to hit us with rate limiting container pulls
* Terraform would be executed by spacelift or something similar.  This will provide an audit trail and also makes it easier for multiple people to work on it
* When a new container is built it automatically gets deployed.  I would evaluate another CI / CD tool to do the actual container deployment.  Terraform is not the best solution for deploying containers or maintaining services
* Add logging, metrics, & alerting
* Create a specific health check endpoint, right now it just uses `/docker` and expects a 200
* Figure out how garble works.
* DNS for the endpoint would be controlled by Terraform