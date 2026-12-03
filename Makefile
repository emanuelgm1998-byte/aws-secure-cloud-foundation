.PHONY: validate fmt
validate:
	bash scripts/validate.sh
fmt:
	terraform fmt -recursive terraform
