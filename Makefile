.PHONY: deploy stop status

deploy:
	nomad job run planka.nomad

stop:
	nomad job stop -purge $(basename planka.nomad .nomad)

status:
	nomad job status $(basename planka.nomad .nomad)
