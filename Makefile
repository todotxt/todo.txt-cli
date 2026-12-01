#
# Makefile for todo.txt
#

SHELL = /bin/bash

INSTALL = /usr/bin/install
INSTALL_PROGRAM = $(INSTALL)
INSTALL_DATA = $(INSTALL) -m 644

prefix = /usr/local

# ifdef check allows the user to pass custom dirs
# as per the README

# The directory to install todo.sh in.
ifdef INSTALL_DIR
	bindir = $(INSTALL_DIR)
else
	bindir = $(prefix)/bin
endif
DEST_COMMAND = $(DESTDIR)$(bindir)/todo.sh

# The directory to install the config file in.
ifdef CONFIG_DIR
	sysconfdir = $(CONFIG_DIR)
else
	sysconfdir = $(prefix)/etc
endif
DEST_CONFIG = $(DESTDIR)$(sysconfdir)/todo/config

ifdef BASH_COMPLETION
	datarootdir = $(BASH_COMPLETION)
else
	datarootdir = $(prefix)/share/bash-completion/completions
endif
DEST_COMPLETION = $(DESTDIR)$(datarootdir)/todo.sh

# generate list of targets from this Makefile
# looks for any lowercase target with a double hash mark (##) on the same line
# and uses the inline comment as the target description
.PHONY: help
.DEFAULT: help
help:                            ## list public targets
	@echo
	@echo todo.txt Makefile
	@echo
	@sed -ne '/^[a-z%-]\+:.*##/ s/:.*##/\t/p' $(word 1, $(MAKEFILE_LIST)) \
	| column -t -s '	'
	@echo

.PHONY: FORCE
FORCE:

# Dynamically detect/generate version file as necessary
# This file will define a variable called VERSION used in
# both todo.sh and this Makefile.
VERSION-FILE: FORCE
	@./GEN-VERSION-FILE
-include VERSION-FILE

# dist/build directory name
DISTNAME=todo.txt_cli-$(VERSION)

# files to copy unmodified into the dist directory
SRC_FILES := todo.cfg todo_completion

# path of SRC_FILES in the dist directory
OUTPUT_FILES := $(patsubst %, $(DISTNAME)/%, $(SRC_FILES))

# all dist files
DISTFILES := $(OUTPUT_FILES) $(DISTNAME)/todo.sh

# create the dist directory
$(DISTNAME): VERSION-FILE
	mkdir -p $(DISTNAME)

# copy SRC_FILES to the dist directory
$(OUTPUT_FILES): $(DISTNAME)/%: %
	cp -f $(*) $(DISTNAME)/

# generate todo.sh
$(DISTNAME)/todo.sh: VERSION-FILE
	sed -e 's/.*@DEV_VERSION@.*/VERSION="'$(VERSION)'"/' todo.sh > $(DISTNAME)/todo.sh
	chmod +x $(DISTNAME)/todo.sh

.PHONY: build
build: $(DISTNAME) $(DISTFILES) USAGE.md  ## create the dist directory and files
	@if [ ! -r ./CLEAN-BUILD ]; then \
		printf '#!/usr/bin/env bash\nPS4=; set -x\n' > ./CLEAN-BUILD; \
		chmod +x ./CLEAN-BUILD; \
	fi
	@echo 'rm -rf $(DISTNAME)' >> ./CLEAN-BUILD

.PHONY: dist
dist: build   ## create the compressed release files
	@if [ ! -r ./CLEAN-DIST ]; then \
		printf '#!/usr/bin/env bash\nPS4=; set -x\n' > ./CLEAN-DIST; \
		chmod +x ./CLEAN-DIST; \
	fi
	tar cf $(DISTNAME).tar $(DISTNAME)
	gzip -f -9 $(DISTNAME).tar
	@echo 'rm -f $(DISTNAME).tar.gz' >> ./CLEAN-DIST
	zip -r -9 $(DISTNAME).zip $(DISTNAME)
	@echo 'rm -f $(DISTNAME).zip' >> ./CLEAN-DIST
	rm -r $(DISTNAME)

.PHONY: clean
clean: test-pre-clean VERSION-FILE   ## remove dist directory and all release files
	@[ ! -x ./CLEAN-BUILD ] || ./CLEAN-BUILD
	@[ ! -x ./CLEAN-DIST ] || ./CLEAN-DIST
	@rm -f ./CLEAN-BUILD ./CLEAN-DIST

.PHONY: install
install: build installdirs   ## local package install
	$(INSTALL_PROGRAM) $(DISTNAME)/todo.sh $(DEST_COMMAND)
	$(INSTALL_DATA) $(DISTNAME)/todo_completion $(DEST_COMPLETION)
	if [ ! -e $(DEST_CONFIG) ]; then \
		sed 's@^\(export TODO_DIR=\).*@\1~/.todo@' $(DISTNAME)/todo.cfg > $(DEST_CONFIG); \
		if sed -i.bak 's@^# \(export TODOTXT_SED_COMMAND=sed\)$$@\1@' $(DEST_CONFIG) 2>/dev/null; then \
			rm -f $(DEST_CONFIG).bak; \
			echo 'This sed supports in-place editing.'; \
		else \
			echo 'Need sed in-place emulation here.'; \
		fi; \
	fi

.PHONY: uninstall
uninstall:   ## uninstall package
	rm -f $(DEST_COMMAND)
	rm -f $(DEST_COMPLETION)
	rm -f $(DEST_CONFIG)

	rmdir $(DESTDIR)$(datarootdir) 2>/dev/null || :
	rmdir $(DESTDIR)$(sysconfdir)/todo

# create local installation directories
.PHONY: installdirs
installdirs:
	mkdir -p \
		$(DESTDIR)$(bindir) \
		$(DESTDIR)$(sysconfdir)/todo \
		$(DESTDIR)$(datarootdir)

.PHONY: doc
doc: README.md USAGE.md  ## generate / update documentation from usage help
README.md: todo.sh todo.cfg
	ONELINE_USAGE=$$(unset $${!TODO_@} $${!TODOTXT_@}; HOME=$(CURDIR) XDG_CONFIG_HOME='' ./$< 2>&1 | sed -n -e 's/^Usage: //p') \
		&& literalOnelineUsage="$$ONELINE_USAGE" \
		&& literalOnelineUsage="$${literalOnelineUsage//\\/\\\\}" \
		&& literalOnelineUsage="$${literalOnelineUsage//&/\\&}" \
		&& sed -i.bak -e "s#^todo\.sh \[-.*\$$#$${literalOnelineUsage//#/\\#}#" README.md \
		&& rm -f README.md.bak
USAGE.md: todo.sh todo.cfg usageToMarkdown
	unset $${!TODO_@} $${!TODOTXT_@}; HOME=$(CURDIR) XDG_CONFIG_HOME='' TODOTXT_VERBOSE=2 ./$< help | sed -e "s|$(CURDIR)|~|g" | ./usageToMarkdown > $@

#
# Testing
#
TESTS = $(wildcard tests/t[0-9][0-9][0-9][0-9]-*.sh)
#TEST_OPTIONS=--verbose

# remove test detritus
test-pre-clean:
	rm -rf tests/test-results "tests/trash directory"*

# run tests and generate test result files
aggregate-results: $(TESTS)

$(TESTS): test-pre-clean
	cd tests && ./$(notdir $@) $(TEST_OPTIONS)

# run tests, print a test result summary, and remove generated test results
test: aggregate-results   ## run tests on the development files
	tests/aggregate-results.sh tests/test-results/t*-*
	rm -rf tests/test-results

disttest: export SRC_DIRECTORY = $(CURDIR)/$(DISTNAME)
disttest: build test    ## run tests on the release files

# Force tests to get run every time
.PHONY: test disttest test-pre-clean aggregate-results $(TESTS)
