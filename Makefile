ROLE := models
.PHONY: test test-standalone-layout test-models-gate
test: test-standalone-layout test-models-gate
test-standalone-layout:
	./test/scripts/assert-layout.sh $(ROLE)
test-models-gate:
	./test/scripts/test-models-gate.sh
