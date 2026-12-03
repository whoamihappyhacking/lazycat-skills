.DEFAULT_GOAL := check
.PHONY: build-skills check

build-skills:
	node scripts/build-skills.mjs

check:
	python3 -B -m unittest discover -s scripts/tests -p 'test_*.py'
	python3 -B scripts/check-repo.py
	node scripts/build-skills.mjs --check
