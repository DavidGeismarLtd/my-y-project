# Issue on maglev update


```bash
bundle update maglevcms

Ignoring debug-1.7.1 because its extensions are not built. Try: gem pristine debug --version 1.7.1
Ignoring rbs-2.8.2 because its extensions are not built. Try: gem pristine rbs --version 2.8.2
Fetching https://github.com/maglevhq/maglev-core.git
Fetching gem metadata from https://rubygems.org/.........
Resolving dependencies...
Could not find compatible versions

Because every version of maglevcms-pro depends on jbuilder ~> 2.11.2
    and every version of maglevcms depends on jbuilder ~> 2.12.0,
    every version of maglevcms-pro is incompatible with maglevcms >= 0.
So, because Gemfile depends on maglevcms >= 0
    and Gemfile depends on maglevcms-pro >= 0,
    version solving has failed.
```

```bash
bundle update maglevcms-pro

Ignoring debug-1.7.1 because its extensions are not built. Try: gem pristine debug --version 1.7.1
Ignoring rbs-2.8.2 because its extensions are not built. Try: gem pristine rbs --version 2.8.2
Fetching https://x-oauth-basic@github.com/maglevhq/maglev-pro.git
Fetching gem metadata from https://rubygems.org/.........
Resolving dependencies...
Could not find compatible versions

Because every version of maglevcms-pro depends on jbuilder ~> 2.12.0
  and every version of maglevcms depends on jbuilder ~> 2.11.2,
  every version of maglevcms-pro is incompatible with maglevcms >= 0.
So, because Gemfile depends on maglevcms >= 0
  and Gemfile depends on maglevcms-pro >= 0,
  version solving has failed.
```