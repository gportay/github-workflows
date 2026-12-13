PREFIX ?= /usr/local
VERSION ?= 13

.PHONY: all
all: helloworld

.PHONY: doc
doc:
	$(MAKE) -C $@ html

.PHONY: test
test: helloworld
	$(CURDIR)/helloworld | grep -q "^Hello World!$$"

.PHONY: version
version:
	@echo $(VERSION)

.PHONY: install
install:
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	cp helloworld $(DESTDIR)$(PREFIX)/bin/helloworld

.PHONY: mostlyclean
mostlyclean:
	rm -f helloworld

.PHONY: clean
clean: mostlyclean
	-$(MAKE) -C doc clean
	rm -f debian/files debian/debhelper-build-stamp debian/*.substvars \
	   -R debian/.debhelper/ debian/tmp/ \
	      debian/github-workflows-helloworld/
	rm -f *.tar.gz src/*.tar.gz *.pkg.tar* \
	   -R src/github-workflows-*/ pkg/github-workflows-*/
	rm -f *.bottle.tar.gz *.bottle.json
	rm -f rpmbuild/SOURCES/*.tar.gz rpmbuild/SPECS/*.spec \
	      rpmbuild/SRPMS/*.rpm rpmbuild/RPMS/*/*.rpm

.PHONY: brew
brew: PATH:=$(CURDIR):$(PATH)
brew: SHELL=dosh
brew: export DOSH_DOCKERFILE=docker/brew/Dockerfile
brew:
	set -e; \
	brew tap-new --no-git local/github-workflows; \
	cp Formula/github-workflows-helloworld.rb "$$(brew --repository local/github-workflows)/Formula/"; \
	brew install --build-bottle local/github-workflows/github-workflows-helloworld; \
	brew test local/github-workflows/github-workflows-helloworld; \
	brew bottle --json local/github-workflows/github-workflows-helloworld; \
	brew style Formula/github-workflows-helloworld.rb; \
	brew audit --strict local/github-workflows/github-workflows-helloworld

.PHONY: deb
deb: PATH:=$(CURDIR):$(PATH)
deb: SHELL=dosh
deb: export DOSH_DOCKERFILE=docker/deb/Dockerfile
deb:
	dpkg-buildpackage -us -uc
	lintian ../github-workflows*.dsc ../github-workflows*.deb

.PHONY: pkg
pkg: PATH:=$(CURDIR):$(PATH)
pkg: SHELL=dosh
pkg: export DOSH_DOCKERFILE=docker/pkg/Dockerfile
pkg:
	makepkg --force --skipchecksums
	shellcheck --shell=bash --exclude=SC2034,SC2154,SC2164 PKGBUILD*
	namcap PKGBUILD* github-workflows*.pkg.tar*

.PHONY: rpm
rpm: PATH:=$(CURDIR):$(PATH)
rpm: SHELL=dosh
rpm: export DOSH_DOCKERFILE=docker/rpm/Dockerfile
rpm:
	cd ~/rpmbuild/SPECS
	rpmbuild --undefine=_disable_source_fetch -ba github-workflows.spec
	rpmlint ~/rpmbuild/SPECS/github-workflows.spec ~/rpmbuild/SRPMS/github-workflows*.rpm ~/rpmbuild/RPMS/github-workflows*.rpm

.PHONY: sources
sources: github-workflows-$(VERSION).tar.gz rpmbuild/SOURCES/v$(VERSION).tar.gz

rpmbuild/SOURCES/v$(VERSION).tar.gz:
rpmbuild/SOURCES/v%.tar.gz: FORCE
	git archive --prefix github-workflows-$*/ --format tar.gz --output $@ HEAD

github-workflows-$(VERSION).tar.gz:
%.tar.gz: FORCE
	git archive --prefix $*/ --format tar.gz --output $@ HEAD

.PHONY: FORCE
FORCE:
