.PHONY: deploy deploy-cloudwan deploy-workloads undeploy undeploy-workloads undeploy-cloudwan

DX_CONNECTION_ID ?= dxcon-xxxxxxxx

deploy: deploy-cloudwan deploy-workloads

deploy-cloudwan:
	aws cloudformation deploy \
		--stack-name core-network-segmentation-dx \
		--template-file core_network.yaml \
		--parameter-overrides DxConnectionId="$(DX_CONNECTION_ID)" \
		--no-fail-on-empty-changeset \
		--region us-east-1

deploy-workloads: CORENETWORK_ID = $(shell aws cloudformation describe-stacks --stack-name "core-network-segmentation-dx" --query 'Stacks[0].Outputs[?OutputKey == `CoreNetworkId`].OutputValue' --output text --region us-east-1)
deploy-workloads: CORENETWORK_ARN = $(shell aws cloudformation describe-stacks --stack-name "core-network-segmentation-dx" --query 'Stacks[0].Outputs[?OutputKey == `CoreNetworkArn`].OutputValue' --output text --region us-east-1)
deploy-workloads:
	aws cloudformation deploy \
		--stack-name segmentation-dx-nvirginia \
		--template-file workloads.yaml \
		--parameter-overrides CoreNetworkId="$(CORENETWORK_ID)" CoreNetworkArn="$(CORENETWORK_ARN)" \
		--no-fail-on-empty-changeset \
		--region us-east-1
	aws cloudformation deploy \
		--stack-name segmentation-dx-canada \
		--template-file workloads.yaml \
		--parameter-overrides CoreNetworkId="$(CORENETWORK_ID)" CoreNetworkArn="$(CORENETWORK_ARN)" \
		--no-fail-on-empty-changeset \
		--region ca-central-1
	aws cloudformation deploy \
		--stack-name segmentation-dx-ireland \
		--template-file workloads.yaml \
		--parameter-overrides CoreNetworkId="$(CORENETWORK_ID)" CoreNetworkArn="$(CORENETWORK_ARN)" \
		--no-fail-on-empty-changeset \
		--region eu-west-1

undeploy: undeploy-workloads undeploy-cloudwan

undeploy-workloads:
	aws cloudformation delete-stack --stack-name segmentation-dx-nvirginia --region us-east-1
	aws cloudformation delete-stack --stack-name segmentation-dx-canada --region ca-central-1
	aws cloudformation delete-stack --stack-name segmentation-dx-ireland --region eu-west-1
	aws cloudformation wait stack-delete-complete --stack-name segmentation-dx-nvirginia --region us-east-1
	aws cloudformation wait stack-delete-complete --stack-name segmentation-dx-canada --region ca-central-1
	aws cloudformation wait stack-delete-complete --stack-name segmentation-dx-ireland --region eu-west-1

undeploy-cloudwan:
	aws cloudformation delete-stack --stack-name core-network-segmentation-dx --region us-east-1
	aws cloudformation wait stack-delete-complete --stack-name core-network-segmentation-dx --region us-east-1
