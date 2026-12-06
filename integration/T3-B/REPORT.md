# T3-B work report: Reported but Reachable?

## Appendix A: every finding

### A.1 Overview

| # | Project | Package | Version | Vulnerability | Category | R1 | R2 | Final | Exploit conditions | Min |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | conduit-nodejs | brace-expansion | 1.1.11 | CVE-2026-13149 | other | not_reachable | not_reachable | not_reachable |  | 5 |
| 2 | conduit-nodejs | express | 4.17.1 | CVE-2024-43796 | other | not_reachable | not_reachable | not_reachable |  | 5 |
| 3 | conduit-nodejs | morgan | 1.10.0 | CVE-2026-15603 | other | reachable |  | reachable | not_plausible | 4 |
| 4 | conduit-nodejs | mysql2 | 2.2.5 | CVE-2024-21507 | db | not_reachable |  | not_reachable |  | 25 |
| 5 | conduit-nodejs | mysql2 | 2.2.5 | CVE-2024-21508 | db | not_reachable |  | not_reachable |  | 1 |
| 6 | conduit-nodejs | mysql2 | 2.2.5 | CVE-2024-21509 | db | not_reachable |  | not_reachable |  | 1 |
| 7 | conduit-nodejs | mysql2 | 2.2.5 | CVE-2024-21511 | db | not_reachable |  | not_reachable |  | 1 |
| 8 | conduit-nodejs | mysql2 | 2.2.5 | CVE-2024-21512 | db | not_reachable |  | not_reachable |  | 1 |
| 9 | conduit-nodejs | mysql2 | 2.2.5 | GHSA-3f6p-5ww8-9rcr | db | not_reachable | not_reachable | not_reachable |  | 1 |
| 10 | conduit-nodejs | mysql2 | 2.2.5 | GHSA-rgwj-5xj2-c3m3 | db | not_reachable |  | not_reachable |  | 1 |
| 11 | conduit-nodejs | sequelize | 6.5.0 | CVE-2023-22578 | db | not_reachable |  | not_reachable |  | 3 |
| 12 | conduit-nodejs | sequelize | 6.5.0 | CVE-2023-22579 | db | not_reachable | not_reachable | not_reachable |  | 2 |
| 13 | conduit-nodejs | sequelize | 6.5.0 | CVE-2023-22580 | db | uncertain |  | uncertain |  | 2 |
| 14 | conduit-nodejs | sequelize | 6.5.0 | CVE-2023-25813 | db | not_reachable | not_reachable | not_reachable |  | 1 |
| 15 | conduit-nodejs | sequelize | 6.5.0 | CVE-2026-30951 | db | not_reachable |  | not_reachable |  | 3 |
| 16 | conduit-nodejs | sequelize | 6.5.0 | CVE-2026-69240 | db | not_reachable | not_reachable | not_reachable |  | 4 |
| 17 | conduit-nodejs | serve-static | 1.14.1 | CVE-2024-43800 | other | not_reachable |  | not_reachable |  | 1 |
| 18 | conduit-nodejs | tar | 6.1.0 | CVE-2026-73566 | other | not_reachable |  | not_reachable |  | 3 |
| 19 | django-realworld | django | 1.10.5 | CVE-2026-53877 | other | not_reachable | not_reachable | not_reachable |  | 3 |
| 20 | django-realworld | pyjwt | 1.4.2 | CVE-2017-11424 | other | reachable | reachable | reachable | not_plausible | 6 |
| 21 | django-realworld | pyjwt | 1.4.2 | CVE-2026-32597 | other | reachable |  | reachable | not_plausible | 2 |
| 22 | flask-realworld | jinja2 | 2.10 | CVE-2019-10906 | other | not_reachable |  | not_reachable |  | 5 |
| 23 | flask-realworld | pyjwt | 1.6.4 | CVE-2026-102268 | other | reachable | not_reachable | not_reachable |  | 4 |
| 24 | flask-realworld | sqlalchemy | 1.2.9 | CVE-2019-7164 | db | not_reachable |  | not_reachable |  | 5 |
| 25 | flask-realworld | sqlalchemy | 1.2.9 | CVE-2019-7548 | db | not_reachable | not_reachable | not_reachable |  | 1 |
| 26 | flask-realworld | werkzeug | 0.14.1 | CVE-2024-34069 | other | not_reachable |  | not_reachable |  | 4 |
| 27 | node-realworld | body-parser | 1.15.0 | CVE-2026-111181 | other | reachable |  | reachable | plausible | 3 |
| 28 | node-realworld | ejs | 2.4.1 | CVE-2017-1000189 | other | not_reachable |  | not_reachable |  | 6 |
| 29 | node-realworld | fresh | 0.3.0 | CVE-2017-16119 | other | reachable | reachable | reachable | plausible | 5 |
| 30 | node-realworld | lodash | 3.10.1 | CVE-2018-16487 | other | not_reachable |  | not_reachable |  | 6 |
| 31 | node-realworld | moment | 2.18.1 | CVE-2022-31129 | other | not_reachable |  | not_reachable |  | 5 |
| 32 | node-realworld | mongodb | 2.1.10 | GHSA-mh5c-679w-hh4r | db | not_reachable |  | not_reachable |  | 2 |
| 33 | node-realworld | mongoose | 4.4.10 | CVE-2019-17426 | db | reachable |  | reachable | plausible | 4 |
| 34 | node-realworld | mongoose | 4.4.10 | CVE-2022-24304 | db | reachable |  | reachable | not_plausible | 5 |
| 35 | node-realworld | mongoose | 4.4.10 | CVE-2022-2564 | db | reachable |  | reachable | not_plausible | 1 |
| 36 | node-realworld | mongoose | 4.4.10 | CVE-2023-3696 | db | uncertain | reachable | reachable | unknown | 3 |
| 37 | node-realworld | mongoose | 4.4.10 | CVE-2024-53900 | db | not_reachable | not_reachable | not_reachable |  | 3 |
| 38 | node-realworld | mongoose | 4.4.10 | CVE-2025-23061 | db | not_reachable |  | not_reachable |  | 1 |
| 39 | node-realworld | mongoose | 4.4.10 | CVE-2026-125116 | db | not_reachable |  | not_reachable |  | 3 |
| 40 | node-realworld | mongoose | 4.4.10 | CVE-2026-125117 | db | uncertain |  | uncertain |  | 3 |
| 41 | node-realworld | mongoose | 4.4.10 | CVE-2026-125118 | db | not_reachable |  | not_reachable |  | 1 |
| 42 | node-realworld | mongoose | 4.4.10 | CVE-2026-125120 | db | not_reachable |  | not_reachable |  | 4 |
| 43 | node-realworld | mongoose | 4.4.10 | CVE-2026-42334 | db | not_reachable |  | not_reachable |  | 1 |
| 44 | node-realworld | mongoose | 4.4.10 | CVE-2026-73562 | db | not_reachable | not_reachable | not_reachable |  | 1 |
| 45 | node-realworld | morgan | 1.7.0 | CVE-2019-5413 | other | reachable |  | reachable | not_plausible | 3 |
| 46 | node-realworld | qs | 6.1.0 | CVE-2017-1000048 | other | not_reachable | not_reachable | not_reachable |  | 3 |
| 47 | node-realworld | tar | 2.2.1 | CVE-2026-73566 | other | not_reachable |  | not_reachable (dev, excluded) |  | 5 |
| 48 | nodegoat | body-parser | 1.18.3 | CVE-2026-12590 | other | not_reachable |  | not_reachable |  | 4 |
| 49 | nodegoat | minimist | 0.0.8 | CVE-2020-7598 | other | not_reachable |  | not_reachable |  | 8 |
| 50 | nodegoat | mongodb | 2.2.36 | GHSA-mh5c-679w-hh4r | db | not_reachable |  | not_reachable |  | 2 |
| 51 | nodegoat | tar | 4.4.8 | CVE-2021-32804 | other | not_reachable |  | not_reachable |  | 4 |
| 52 | nodegoat | tar | 4.4.8 | CVE-2021-37701 | other | not_reachable |  | not_reachable |  | 1 |
| 53 | nodegoat | tar | 4.4.8 | CVE-2021-37712 | other | not_reachable |  | not_reachable |  | 1 |
| 54 | nodegoat | utile | 0.3.0 | NSWG-ECO-445 | other | not_reachable |  | not_reachable |  | 4 |
| 55 | tanem-bookshelf | convict | 6.2.1 | CVE-2022-22143 | other | reachable |  | reachable | not_plausible | 5 |
| 56 | tanem-bookshelf | convict | 6.2.1 | CVE-2026-33863 | other | reachable | reachable | reachable | not_plausible | 2 |
| 57 | tanem-bookshelf | knex | 0.21.21 | CVE-2016-20018 | db | uncertain |  | uncertain |  | 3 |
| 58 | tanem-bookshelf | semver | 7.3.5 | CVE-2022-25883 | other | not_reachable |  | not_reachable |  | 6 |
| 59 | tanem-bookshelf | serve-static | 1.14.2 | CVE-2024-43800 | other | not_reachable |  | not_reachable |  | 2 |
| 60 | tanem-bookshelf | tar | 6.1.0 | CVE-2026-59871 | other | not_reachable |  | not_reachable |  | 2 |

### A.2 Per-finding evidence

**1. brace-expansion 1.1.11, CVE-2026-13149 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: expand(str, isTop) at index.js:100 in brace-expansion 1.1.11, entered via exported expandTop (index.js:65); advisory GHSA-3jxr-9vmj-r5cp names expand()/expand_
- Source: https://avd.aquasec.com/nvd/cve-2026-13149
- Evidence: bcrypt.js:5 find() -> pre-binding.js; Run() only defines closures (node-pre-gyp.js:70-90); rimraf required only in napi.js:169,177 (build.js:21,25; configure.js:46) and clean.js:7 (dynamic require node-pre-gyp.js:81, CLI only); no path to rimraf/glob/minimatch/brace-expansion (estimated time)
- R2 (not_reachable): transitive: bcrypt@5.0.1 > @mapbox/node-pre-gyp@1.0.0 > rimraf@3.0.2 > glob@7.1.6 > minimatch@3.0.4 > brace-expansion@1.1.11 (npm ls --omit=dev). App uses only bcrypt.hash/compare (utils/password.js:1,7,18). bcrypt.js:3 loads node-pre-gyp at runtime only for find() (lib/node-pre-gyp.js:53, pre-binding.js). rimraf is required lazily in util/napi.js:169,177 inside swap_build_dir_out/in, called only from build.js:21,25 and configure.js:46; commands load lazily (node-pre-gyp.js:81). expand() runs only at install/build time, never at runtime.

**2. express 4.17.1, CVE-2024-43796 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: response.redirect() (express 4.17.1)
- Source: https://github.com/advisories/GHSA-qw6h-vgh9-j6wx
- Evidence: grep redirect/sendFile/download in app code (excluding node_modules): 0 hits; res.redirect() never called; only express features used are routing/json
- R2 (not_reachable): direct dependency (npm ls --omit=dev: conduit_nodejs > express@4.17.1); loaded at index.js:2 (app = express() at :21) and used in routes/*.js, but no call to res.redirect() anywhere in app code (grep -rn "redirect" outside node_modules: no matches). Vulnerable function never called.

**3. morgan 1.10.0, CVE-2026-15603 (conduit-nodejs)** - R1 `reachable`, final `reachable`
- Function: token value output in morgan index.js (no escaping of U+0085/U+2028/U+2029)
- Source: https://github.com/advisories/GHSA-jxfw-x594-9x9m
- Evidence: index.js:64 app.use(morgan('tiny')) runs morgan's token formatting on every request; morgan 1.10.0 has no escaping of token values at all (grep index.js: no escape helper). Exploit conditions: tiny format has no remote-user token; :url is the only attacker-influenced token, and Node decodes non-ASCII URL bytes as Latin-1 so U+2028 is unlikely to arrive intact
- Exploit conditions not_plausible: tiny format has no remote-user token; :url is the only attacker-influenced token and Node delivers non-ASCII URL bytes as Latin-1

**4. mysql2 2.2.5, CVE-2024-21507 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: keyFromFields
- Source: https://avd.aquasec.com/nvd/cve-2024-21507
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**5. mysql2 2.2.5, CVE-2024-21508 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: readCodeFor (supportBigNumbers/bigNumberStrings)
- Source: https://avd.aquasec.com/nvd/cve-2024-21508
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**6. mysql2 2.2.5, CVE-2024-21509 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: parserFn in text_parser.js and binary_parser.js
- Source: https://avd.aquasec.com/nvd/cve-2024-21509
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**7. mysql2 2.2.5, CVE-2024-21511 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: readCodeFor
- Source: https://access.redhat.com/security/cve/CVE-2024-21511
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**8. mysql2 2.2.5, CVE-2024-21512 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: nestTables handling of fields/tables
- Source: https://avd.aquasec.com/nvd/cve-2024-21512
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**9. mysql2 2.2.5, GHSA-3f6p-5ww8-9rcr (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: mysql_clear_password auth plugin (lib/commands/auth_switch.js)
- Source: https://github.com/advisories/GHSA-3f6p-5ww8-9rcr
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)
- R2 (not_reachable): direct dependency (npm ls --omit=dev: conduit_nodejs > mysql2@2.2.5) but not used at runtime: active sequelize dialect is postgres (dbConnection.js:19-20), mysql configs at :4-8 and :12-18 are commented out, and app code never requires mysql2 (only package.json). In addition mysql2 2.2.5 has no mysql_clear_password plugin: lib/auth_plugins/ has only caching_sha2_password, mysql_native_password, sha256_password; auth_switch.js:4-8 registers only these; unknown plugin throws an error (auth_switch.js:47-51). App registers no custom authPlugins. Vulnerable code absent; scanner match is by version range only.

**10. mysql2 2.2.5, GHSA-rgwj-5xj2-c3m3 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: handleCompressedPacket() in lib/compressed_protocol.js (zlib.inflate, line 43)
- Source: https://github.com/advisories/GHSA-rgwj-5xj2-c3m3
- Evidence: dbConnection.js:20 active dialect 'postgres'; mysql dialects only in commented blocks (lines 5,13); sequelize 6.5.0 lib/sequelize.js:327-328 loads dialects/mysql only for case 'mysql'; mysql2 never loaded; no other mysql reference in app code (grep)

**11. sequelize 6.5.0, CVE-2023-22578 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: attribute handling in query-generator (raw attributes with parentheses)
- Source: https://github.com/advisories/GHSA-f598-mfpv-gmfx
- Evidence: App attributes are constant string arrays without parentheses (controllers/articles.js:181-234, comments.js:78); the raw-attribute branch is only taken for strings containing '(' ; no user input reaches attributes

**12. sequelize 6.5.0, CVE-2023-22579 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: getWhereConditions fall-through for non-object where
- Source: https://github.com/advisories/GHSA-vqfx-gj96-3w95
- Evidence: All where options in app code are plain object literals (e.g. articles.js:~277 where {UserEmail: [...]}) ; fall-through only occurs for a non-object top-level where (e.g. a Date)
- R2 (not_reachable): sequelize@6.5.0 used at runtime (active dialect postgres, dbConnection.js:19-20). getWhereConditions is called on finders, but every app call passes a plain object literal as top-level where: controllers/articles.js:160,182,202,214,219,272; comments.js:28,72,118; profile.js:7,41,74. Plain objects return early at query-generator.js:2666-2671 (_.isPlainObject -> whereItemsQuery); the flawed fall-through return 1=1 at query-generator.js:2714 (invalid top-level types such as Date) is never executed. User values appear only nested inside the object, not at top level.

**13. sequelize 6.5.0, CVE-2023-22580 (conduit-nodejs)** - R1 `uncertain`, final `uncertain`
- Function: unspecified (improper input filtering, fix in 6.28.1)
- Source: https://osv.dev/vulnerability/GHSA-8c25-f3mj-v6h8
- Evidence: Advisory gives no function or trigger ('improper input filtering'); OSV lists fix PRs 15375 and 15699 (same release 6.28.1 as rows 15) but does not say which code path; cannot decide without reading the PRs

**14. sequelize 6.5.0, CVE-2023-25813 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: replacements option combined with where in findAll / sequelize.query
- Source: https://github.com/advisories/GHSA-wrh9-cjv3-2hpw
- Evidence: grep 'replacements' in app code: 0 hits; only sequelize.query call is controllers/articles.js:~262 with no options argument
- R2 (not_reachable): sequelize@6.5.0 used at runtime (active dialect postgres, dbConnection.js:19-20). No replacements option anywhere in app code (grep: no matches). Only raw query is controllers/articles.js:262 sequelize.query(query) with no options; replacement substitution runs only if options.replacements is set (lib/sequelize.js:582-586), so the vulnerable branch never executes. Finders use plain where objects only. Note (not this CVE): articles.js:258-261 builds SQL by interpolating req.user.email into a template string, an application-level SQL injection that SCA does not report.

**15. sequelize 6.5.0, CVE-2026-30951 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: _traverseJSON() in lib/dialects/abstract/query-generator.js (JSON/JSONB where, :: cast)
- Source: https://github.com/advisories/GHSA-6457-6jrx-69cr
- Evidence: _traverseJSON is called at query-generator.js:2439 only inside the branch at :2337 (field type instanceof DataTypes.JSON); no JSON/JSONB column in models/

**16. sequelize 6.5.0, CVE-2026-69240 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: escape() in sql-string.js, oracle branch (TO_DATE/TO_TIMESTAMP)
- Source: https://avd.aquasec.com/nvd/cve-2026-69240
- Evidence: No oracle dialect in sequelize 6.5.0 lib/dialects (abstract, mariadb, mssql, mysql, postgres, sqlite); active dialect postgres (dbConnection.js:20)
- R2 (not_reachable): sequelize@6.5.0 has no oracle dialect (lib/dialects/: abstract, mariadb, mssql, mysql, postgres, sqlite) and lib/sql-string.js contains no oracle/TO_DATE/TO_TIMESTAMP branch (grep: no matches). App active dialect is postgres (dbConnection.js:19-20); mysql configs at :4-8 and :12-18 are commented out. Vulnerable code absent in this version and dialect not used.

**17. serve-static 1.14.1, CVE-2024-43800 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: serve-static redirect handling (express.static)
- Source: https://github.com/advisories/GHSA-cm22-4g7w-348p
- Evidence: grep express.static/serve-static in app code: 0 hits; serve-static is loaded only as a dependency of express and never invoked (same evidence as row 3)

**18. tar 6.1.0, CVE-2026-73566 (conduit-nodejs)** - R1 `not_reachable`, final `not_reachable`
- Function: filesFilter/mapHas in tar list.ts (tar.t / tar.x with member list)
- Source: https://github.com/advisories/GHSA-r292-9mhp-454m
- Evidence: tar is required only by node-pre-gyp lib/install.js, package.js, testpackage.js (install-time CLI commands); bcrypt.js:5 calls only nodePreGyp.find at runtime; app code never requires tar (grep); chain bcrypt -> node-pre-gyp -> tar

**19. django 1.10.5, CVE-2026-53877 (django-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: django.contrib.gis.gdal.GDALRaster (vsi_buffer)
- Source: https://github.com/advisories/GHSA-crhf-3pfg-w68w
- Evidence: settings.py INSTALLED_APPS (lines 33-49) has no django.contrib.gis; grep gis/gdal/raster in app code: no usage (only substring matches in 'register'); GDALRaster lives in django.contrib.gis.gdal, which is never imported
- R2 (not_reachable): django 1.10.5 is used, but GeoDjango is not: INSTALLED_APPS (conduit/settings.py:33-49) has no django.contrib.gis; third-party apps are corsheaders, django_extensions, rest_framework (no GIS package). grep for gis/gdal/GDALRaster/vsi_buffer in app .py files finds only false matches in register/registration (articles/urls.py:11, authentication/serializers.py:10, views.py:13). GDALRaster is never constructed. db_component=no: flaw is in the GDAL raster wrapper, not the ORM.

**20. pyjwt 1.4.2, CVE-2017-11424 (django-realworld)** - R1 `reachable`, final `reachable`
- Function: HMACAlgorithm.prepare_key (PEM key check)
- Source: https://github.com/advisories/GHSA-r9jw-mwhq-wp62
- Evidence: authentication/backends.py:78 jwt.decode(token, settings.SECRET_KEY) and models.py:134 jwt.encode use the default HS256 path, which runs HMACAlgorithm.prepare_key (the advisory function). Exploit condition not met: verification key is SECRET_KEY, not a PKCS1 PEM public key
- R2 (reachable): App path: authentication/backends.py:78 jwt.decode(token, settings.SECRET_KEY) on every authenticated request (also models.py:134-137 jwt.encode HS256) -> api_jws.py:108 decode -> :174 _verify_signature (algorithms=None, so alg taken from token header, check at :178 skipped) -> :182-183 alg_obj.prepare_key -> algorithms.py:114 HMACAlgorithm.prepare_key, whose invalid_strings (:121-125) lists BEGIN PUBLIC KEY, BEGIN CERTIFICATE and ssh-rsa but not BEGIN RSA PUBLIC KEY (PKCS1). Flawed check runs on every call. Exploit conditions: key confusion needs a PKCS1 RSA public key as verification key; here the key is a random string SECRET_KEY (settings.py:23), so not exploitable in this configuration. decode does not pin algorithms. SECRET_KEY is hardcoded in the repo (app issue, not this CVE).
- Exploit conditions not_plausible: verification key is the SECRET_KEY string, not a PKCS1 PEM public key

**21. pyjwt 1.4.2, CVE-2026-32597 (django-realworld)** - R1 `reachable`, final `reachable`
- Function: jwt.decode header processing (crit not validated)
- Source: https://github.com/advisories/GHSA-752w-5fwx-jx9f
- Evidence: authentication/backends.py:78 jwt.decode() processes the JWS header on every authenticated request; PyJWT 1.4.2 has no crit validation (added in 2.12.0). Exploit needs a validly signed token, so impact is limited
- Exploit conditions not_plausible: attacker also needs a validly signed token; impact limited

**22. jinja2 2.10, CVE-2019-10906 (flask-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: jinja2.sandbox str.format_map (sandbox escape)
- Source: https://github.com/advisories/GHSA-462w-v97r-4m45
- Evidence: No jinja2 sandbox / SandboxedEnvironment / render_template_string in app code (grep); no HTML templates; JSON API only; jinja2 is loaded only as a Flask dependency

**23. pyjwt 1.6.4, CVE-2026-102268 (flask-realworld)** - R1 `reachable`, final `not_reachable`
- Function: HMACAlgorithm.prepare_key PEM check (invalid_strings in 1.6.4)
- Source: https://github.com/advisories/GHSA-ffc3-869f-jxw9
- Evidence: PyJWT 1.6.4 has no is_pem_format (grep); the older PEM check is invalid_strings in HMACAlgorithm.prepare_key (jwt/algorithms.py:142-149), which runs whenever flask-jwt-extended verifies an HS256 token (extensions.py:48 JWTManager; @jwt_required routes). Exploit conditions not met: no mixed HMAC/asymmetric algorithms, no PEM key. Judgement call: advisory names is_pem_format (2.x)
- R2 (not_reachable): pyjwt 1.6.4 is used via flask_jwt_extended (extensions.py:7 JWTManager, app.py:34 init_app; jwt_required in articles/views.py:7, profile/views.py:5, user/views.py:5). The vulnerable function is_pem_format does not exist in 1.6.4 (grep -rn is_pem_format jwt/: no matches); HMACAlgorithm.prepare_key there uses the older invalid_strings substring list (algorithms.py:142-152, includes BEGIN RSA PUBLIC KEY). Labelled by the specific function named in the advisory; older guard weaknesses belong to CVE-2017-11424 / CVE-2022-29217. Scanner match is by version range only (fixed 2.14.0). Exploit precondition also not met in config: settings.py has no JWT_ALGORITHM or public-key setting, so no mixed HMAC/asymmetric allow-list (default HMAC not verified in flask_jwt_extended source).
- Consensus: Advisory function is_pem_format absent in 1.6.4; equivalent check invalid_strings in HMACAlgorithm.prepare_key. R2 ran the advisory's mutated PEM formats against PyJWT 1.6.4 and the old check rejects all of them, so the CVE bypass does not work in this version. R1 had labelled reachable from reading the code.

**24. sqlalchemy 1.2.9, CVE-2019-7164 (flask-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: Query.order_by with attacker-controlled string
- Source: https://github.com/advisories/GHSA-887w-45rq-vxgf
- Evidence: Only order_by call is conduit/articles/views.py:120 order_by(Article.createdAt.desc()), a column expression, not a user-controlled string; no group_by, text() or execute() in app code (grep)

**25. sqlalchemy 1.2.9, CVE-2019-7548 (flask-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: Query.group_by with attacker-controlled string
- Source: https://github.com/advisories/GHSA-38fc-9xqv-7f7q
- Evidence: Only order_by call is conduit/articles/views.py:120 order_by(Article.createdAt.desc()), a column expression, not a user-controlled string; no group_by, text() or execute() in app code (grep)
- R2 (not_reachable): sqlalchemy 1.2.9 (prod, Pipfile.lock:313-318) used at runtime via Flask-SQLAlchemy 2.3.2 (Pipfile.lock:171-177; imports at conduit/database.py:3, user/views.py:6). App code never calls group_by (grep -rn group_by: no matches). The only order_by is articles/views.py:120 with a column expression Article.createdAt.desc(), not a string. No text() raw SQL (grep matches only app_context/shell_context). Flask-SQLAlchemy 2.3.2 source has no group_by( call (grep: no matches). The string-to-literal branch of group_by is never executed.

**26. werkzeug 0.14.1, CVE-2024-34069 (flask-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: werkzeug debugger (DebuggedApplication)
- Source: https://github.com/advisories/GHSA-2g68-c3qc-8985
- Evidence: autoapp.py:8 CONFIG = DevConfig if get_debug_flag() else ProdConfig; ProdConfig DEBUG=False (settings.py:36); README.rst:46 says FLASK_DEBUG must not be set in production; werkzeug debugger only active in debug mode, so reachable only in a dev deployment

**27. body-parser 1.15.0, CVE-2026-111181 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: body-parser decompression stream (no error listener)
- Source: https://avd.aquasec.com/nvd/cve-2026-111181
- Evidence: app.js:22 bodyParser.json() and :21 urlencoded run on every request; body-parser 1.15.0 pipes Content-Encoding gzip/deflate bodies into a decompression stream (read.js); the client controls the header, no guard in app. Remotely triggerable crash
- Exploit conditions plausible: any client can send Content-Encoding gzip with trailing bytes; no guard in the app

**28. ejs 2.4.1, CVE-2017-1000189 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: ejs.renderFile (localNames override)
- Source: https://avd.aquasec.com/nvd/cve-2017-1000189
- Evidence: No view engine, ejs or render() in app code (grep); app.js only calls mongoose.set (line 37); the API returns JSON only; ejs is listed in package.json but never loaded

**29. fresh 0.3.0, CVE-2017-16119 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: fresh() header parsing (req.fresh)
- Source: https://avd.aquasec.com/nvd/cve-2017-16119
- Evidence: express 4.13.4 response.js:188-189 res.send calls req.fresh; request.js:435-444 req.fresh getter calls fresh(headers) for GET/HEAD; the API answers via res.json -> res.send on every route, request headers are client-controlled. Remotely triggerable regex DoS
- R2 (reachable): transitive via direct dependency express@4.13.4 (package.json:24; yarn.lock:1092 express block lists fresh 0.3.0 at :1107). App sends JSON on many GET routes (routes/api/articles.js:79,115,135,148,240; app.js:64,75) -> express res.json -> res.send, which sets ETag (response.js:179-184) and checks req.fresh (response.js:189) -> request.js:435-444 getter calls fresh(this.headers, ...) for GET/HEAD -> fresh/index.js:40 noneMatch.split(/ *, */) whenever the request has an If-None-Match header. ETag not disabled in app (grep etag: no matches). Exploit conditions: If-None-Match is fully attacker-controlled, so a crafted header on any GET JSON route reaches the vulnerable regex (ReDoS, event-loop blocking).
- Exploit conditions plausible: client-controlled request headers are parsed by fresh() on every GET

**30. lodash 3.10.1, CVE-2018-16487 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: lodash merge / mergeWith / defaultsDeep
- Source: https://avd.aquasec.com/nvd/cve-2018-16487
- Evidence: lodash 3.10.1 enters via express-jwt 3.3.0 (yarn.lock:1072; routes/auth.js:1); express-jwt lib/index.js only requires lodash (line 5), grep for _.merge/mergeWith/defaultsDeep in express-jwt lib: 0 hits; app code never uses lodash; other parent cli-table2 is a newman (dev) dependency

**31. moment 2.18.1, CVE-2022-31129 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: moment string parsing (RFC 2822 regex)
- Source: https://avd.aquasec.com/nvd/cve-2022-31129
- Evidence: joi 6.10.1 date.js requires moment (line 7), but jsonwebtoken 7.1.9 sign.js has no Joi.date() in its options schema (grep: 0 hits); models/User.js:35 jwt.sign uses constant options; moment's string parser never receives user input

**32. mongodb 2.1.10, GHSA-mh5c-679w-hh4r (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: Db.collection with invalid collection name (uncaught exception)
- Source: https://github.com/advisories/GHSA-mh5c-679w-hh4r
- Evidence: mongoose.model() registers fixed collection names defined in models/*.js; no collection name comes from user input, so the invalid-collection-name exception path is never triggered

**33. mongoose 4.4.10, CVE-2019-17426 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: query casting of selector objects ($ne) in find/findOne
- Source: https://avd.aquasec.com/nvd/cve-2019-17426
- Evidence: routes/api/articles.js:49 User.findOne({username: req.query.author}) and config/passport.js:10 User.findOne({email: email}) pass request-controlled values to a string field; Express query parsing yields objects (?author[$ne]=x), mongoose 4.4.10 has no sanitizeFilter. Likely exploitable
- Exploit conditions plausible: req.query.author and the JSON email reach findOne as objects ($ne)

**34. mongoose 4.4.10, CVE-2022-24304 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: Schema.path() with __proto__ path
- Source: https://avd.aquasec.com/nvd/cve-2022-24304
- Evidence: models/Article.js:6, Comment.js:3, User.js:7 new mongoose.Schema({...}) call Schema.prototype.path (schema.js:415) for every field at startup; mongoose 4.4.10 schema.js and document.js have no __proto__ guard (grep: 0 hits) so the flaw exists; path names are constants, so attacker cannot supply a __proto__ path. Judgement call
- Exploit conditions not_plausible: schema paths are constants in app code

**35. mongoose 4.4.10, CVE-2022-2564 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: Schema.path() with __proto__ path
- Source: https://avd.aquasec.com/nvd/cve-2022-2564
- Evidence: models/Article.js:6, Comment.js:3, User.js:7 new mongoose.Schema({...}) call Schema.prototype.path (schema.js:415) for every field at startup; mongoose 4.4.10 schema.js and document.js have no __proto__ guard (grep: 0 hits) so the flaw exists; path names are constants, so attacker cannot supply a __proto__ path. Judgement call
- Exploit conditions not_plausible: schema paths are constants in app code

**36. mongoose 4.4.10, CVE-2023-3696 (node-realworld)** - R1 `uncertain`, final `reachable`
- Function: unspecified (prototype pollution, fix commits e29578d, f1efabf, 305ce4f)
- Source: https://osv.dev/vulnerability/GHSA-9m93-w8w6-76hh
- Evidence: Advisory gives no function or trigger ('prototype pollution prior to 7.3.3/6.11.3/5.13.20'); OSV lists fix commits e29578d, f1efabf, 305ce4f without a description; not decided without reading the diffs
- R2 (reachable): mongoose@4.4.10 direct dependency (app.js:10, models/*.js:1). App loads documents on most requests: config/passport.js:10 User.findOne, routes/api/articles.js:10,22,49,50,66,73,101,105,126,143 (find/findOne/findById). Query results are hydrated in query.js:1127 (find, per doc) and :1494 (findOne) via .init -> Document.prototype.init (document.js:267) -> init(this, doc, this._doc) (:289) -> init() at document.js:308, which iterates Object.keys(obj) (:311,317-318) and recurses into nested objects (:322-328) or assigns doc[i]=obj[i] (:345) with no __proto__/constructor check; the fix commits (305ce4f/e29578d/f1efabf) add exactly that check in this loop. Missing check runs on every document load. Exploit conditions: requires a stored document containing a __proto__ key; app uses no $rename (grep: no matches) and writes go through mongoose schemas; whether the driver deserialises such a key as an own property was not verified, so exploitation looks hard but was not ruled out.
- Consensus: R2 traced the init() key loop in lib/document.js on the query hydration path (no __proto__ guard); R1 had left it uncertain pending the fix diff, which was not inspected
- Exploit conditions unknown: reachable via the init() key loop on query hydration; keys come from stored documents and the app writes through fixed schemas, but whether an attacker can store a __proto__ key was not checked

**37. mongoose 4.4.10, CVE-2024-53900 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: populate() match with $where
- Source: https://avd.aquasec.com/nvd/cve-2024-53900
- Evidence: populate() calls in routes/api/articles.js (lines 11, 70, 108, 144, 229) never pass a match option; $where in match needs populate({match}); no user input reaches a populate match
- R2 (not_reachable): mongoose@4.4.10 direct dependency. Fix commits (33679bc/bbb6fa7/c9e86bf) add a throw when populate() match contains $where; tests trigger it only via populate({path, match: {$where: ...}}). App calls populate without any match: routes/api/articles.js:11,70,108 populate('author'), :144 populate('author').execPopulate(), :229-238 populate({path:'comments', populate:{path:'author'}, options:{sort:{createdAt:'desc'}}}). No $where anywhere in app code (grep: no matches); match in models/User.js:8-9 is a schema regex validator, not a populate option. The vulnerable match/$where branch is never executed. (Helper files of the fix do not exist in 4.4.10; populate logic then lived in lib/model.js.)

**38. mongoose 4.4.10, CVE-2025-23061 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: populate() match with nested $where
- Source: https://avd.aquasec.com/nvd/cve-2025-23061
- Evidence: populate() calls in routes/api/articles.js (lines 11, 70, 108, 144, 229) never pass a match option; $where in match needs populate({match}); no user input reaches a populate match

**39. mongoose 4.4.10, CVE-2026-125116 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: discriminator key lookup (__t)
- Source: https://avd.aquasec.com/nvd/cve-2026-125116
- Evidence: grep discriminator/.virtual(/updateOne/findOneAndUpdate/.update( in routes, models, config: 0 hits; no discriminators, no Schema.virtual, no update casting; updates use explicit field assignment + save()

**40. mongoose 4.4.10, CVE-2026-125117 (node-realworld)** - R1 `uncertain`, final `uncertain`
- Function: init / $__set / utils.mergeClone inherited-property handling
- Source: https://avd.aquasec.com/nvd/cve-2026-125117
- Evidence: init(), $__set and utils.mergeClone run on every document load/save, but the advisory targets 6.x-9.x code that descends into inherited properties; not verified that mongoose 4.4.10 does the same; exploit would need attacker-controlled keys in stored documents

**41. mongoose 4.4.10, CVE-2026-125118 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: Schema.prototype.virtual
- Source: https://avd.aquasec.com/nvd/cve-2026-125118
- Evidence: grep discriminator/.virtual(/updateOne/findOneAndUpdate/.update( in routes, models, config: 0 hits; no discriminators, no Schema.virtual, no update casting; updates use explicit field assignment + save()

**42. mongoose 4.4.10, CVE-2026-125120 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: countDocuments sanitizeFilter handling
- Source: https://avd.aquasec.com/nvd/cve-2026-125120
- Evidence: grep countDocuments/sanitizeFilter in mongoose 4.4.10 lib: 0 hits (feature does not exist in the installed version); app calls Article.count(query), articles.js:~77, and never sanitizeFilter

**43. mongoose 4.4.10, CVE-2026-42334 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: sanitizeFilter $nor handling
- Source: https://avd.aquasec.com/nvd/cve-2026-42334
- Evidence: grep countDocuments/sanitizeFilter in mongoose 4.4.10 lib: 0 hits (feature does not exist in the installed version); app calls Article.count(query), articles.js:~77, and never sanitizeFilter

**44. mongoose 4.4.10, CVE-2026-73562 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: update casting (Schema._getSchema / path getter)
- Source: https://avd.aquasec.com/nvd/cve-2026-73562
- Evidence: grep discriminator/.virtual(/updateOne/findOneAndUpdate/.update( in routes, models, config: 0 hits; no discriminators, no Schema.virtual, no update casting; updates use explicit field assignment + save()
- R2 (not_reachable): mongoose@4.4.10 direct dependency. Trigger needs a user-controlled update object passed to a query update (e.g. updateOne(filter, req.body)). App never calls update/updateOne/updateMany/findOneAndUpdate/findByIdAndUpdate and never uses $set (grep: no matches). req.body is used only via field-by-field assignment then save() (routes/api/articles.js:156-169, users.js:20-33) and document constructors new Article(req.body.article) (articles.js:129), new Comment(req.body.comment) (:252), which go through Document set, not update casting. In addition the polluted properties $fullPath and $parentSchemaDocArray do not exist in mongoose 4.4.10 lib (grep: no matches). Vulnerable code path absent and not triggered.

**45. morgan 1.7.0, CVE-2019-5413 (node-realworld)** - R1 `reachable`, final `reachable`
- Function: compile() format-string handling (index.js:373)
- Source: https://avd.aquasec.com/nvd/cve-2019-5413
- Evidence: app.js:20 morgan('dev') -> developmentFormatLine compiles its format with compile() at morgan index.js:201 (constant strings) on first use; compile() is the vulnerable function. Exploit condition not met: the format string is a constant, not user input
- Exploit conditions not_plausible: format string is the constant 'dev', not user input

**46. qs 6.1.0, CVE-2017-1000048 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: qs parse (prototype override protection)
- Source: https://avd.aquasec.com/nvd/cve-2017-1000048
- Evidence: app.js:21 bodyParser.urlencoded({ extended: false }); body-parser 1.15.0 urlencoded.js:51-65 loads qs (parser('qs'), line 129) only when extended is true; json() does not use qs
- R2 (not_reachable): qs@6.1.0 comes only from body-parser@1.15.0 (yarn.lock:253 block, qs 6.1.0 at :264; express@4.13.4 uses a different qs 4.0.0 at :1114). App configures bodyParser.urlencoded({ extended: false }) (app.js:21) and bodyParser.json() (:22). In body-parser 1.15.0, extended=false selects simpleparser (lib/types/urlencoded.js:51,64-66), which uses Node querystring (:235-239); qs is required only via parser('qs') inside extendedparser (:125-129, :215-216). json.js does not use qs. qs@6.1.0 is never loaded, so qs.parse is never called.

**47. tar 2.2.1, CVE-2026-73566 (node-realworld)** - R1 `not_reachable`, final `not_reachable`
- Function: filesFilter/mapHas in tar list.ts (tar.t / tar.x with member list)
- Source: https://github.com/advisories/GHSA-r292-9mhp-454m
- Evidence: tar 2.2.1 chain: nodemon (devDependencies, package.json:41) -> chokidar -> fsevents (macOS-only optional) -> node-pre-gyp -> tar-pack -> tar (yarn.lock:525,1235,2295,3316); dev-only tooling, install-time use only; app code never requires tar. Scan flagged scope=prod wrongly (yarn.lock has no dev markers)

**48. body-parser 1.18.3, CVE-2026-12590 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: body-parser limit option parsing (bytes.parse returns null)
- Source: https://avd.aquasec.com/nvd/cve-2026-12590
- Evidence: server.js:71-75 bodyParser.json() and bodyParser.urlencoded({extended:false}) are configured without a limit option, so the 100kb default applies; the flaw needs an invalid limit (unparseable string/NaN) and none is set anywhere in app code

**49. minimist 0.0.8, CVE-2020-7598 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: minimist parse (__proto__/constructor payload)
- Source: https://avd.aquasec.com/nvd/cve-2020-7598
- Evidence: minimist 0.0.8 enters via mkdirp 0.5.1 (forever 2.0.0 and node-pre-gyp 0.12.0, per npm ls); mkdirp 0.5.1 requires minimist only in bin/cmd.js:4 (its CLI), not in its library; app code never requires minimist or mkdirp

**50. mongodb 2.2.36, GHSA-mh5c-679w-hh4r (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: Db.collection with invalid collection name (uncaught exception)
- Source: https://github.com/advisories/GHSA-mh5c-679w-hh4r
- Evidence: all db.collection() names are string literals (contributions-dao.js:14, user-dao.js:15 and :110, profile-dao.js:13, allocations-dao.js:15, benefits-dao.js:13, memos-dao.js:13); no collection name comes from user input, so the invalid-name exception path is never triggered

**51. tar 4.4.8, CVE-2021-32804 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: tar extraction: absolute path sanitization
- Source: https://avd.aquasec.com/nvd/cve-2021-32804
- Evidence: tar 4.4.8 enters via forever 2.0.0 -> forever-monitor -> chokidar 2.1.8 -> fsevents 1.2.9 (macOS-only optional) -> node-pre-gyp 0.12.0 -> tar (npm ls); tar is used by node-pre-gyp install/package CLI commands only; app code never requires tar; forever is only the process launcher (Procfile: ./node_modules/.bin/forever -m 5 server.js), not imported by server.js

**52. tar 4.4.8, CVE-2021-37701 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: tar extraction: symlink / directory cache poisoning
- Source: https://avd.aquasec.com/nvd/cve-2021-37701
- Evidence: tar 4.4.8 enters via forever 2.0.0 -> forever-monitor -> chokidar 2.1.8 -> fsevents 1.2.9 (macOS-only optional) -> node-pre-gyp 0.12.0 -> tar (npm ls); tar is used by node-pre-gyp install/package CLI commands only; app code never requires tar; forever is only the process launcher (Procfile: ./node_modules/.bin/forever -m 5 server.js), not imported by server.js

**53. tar 4.4.8, CVE-2021-37712 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: tar extraction: symlink / directory cache poisoning
- Source: https://avd.aquasec.com/nvd/cve-2021-37712
- Evidence: tar 4.4.8 enters via forever 2.0.0 -> forever-monitor -> chokidar 2.1.8 -> fsevents 1.2.9 (macOS-only optional) -> node-pre-gyp 0.12.0 -> tar (npm ls); tar is used by node-pre-gyp install/package CLI commands only; app code never requires tar; forever is only the process launcher (Procfile: ./node_modules/.bin/forever -m 5 server.js), not imported by server.js

**54. utile 0.3.0, NSWG-ECO-445 (nodegoat)** - R1 `not_reachable`, final `not_reachable`
- Function: utile.base64.encode/decode (new Buffer(input))
- Source: https://hackerone.com/reports/321701
- Evidence: utile 0.3.0 enters via forever 2.0.0 and forever-monitor (npm ls); app code (server.js) never requires utile or forever (Procfile launches forever as a separate process); forever and forever-monitor only call utile.randomString (forever.js:412,435; monitor.js:47), never utile.base64, where new Buffer(input) is used (base64.js:19,37)

**55. convict 6.2.1, CVE-2022-22143 (tanem-bookshelf)** - R1 `reachable`, final `reachable`
- Function: convict() schema and default handling (prototype pollution)
- Source: https://avd.aquasec.com/nvd/cve-2022-22143
- Evidence: config/index.js:10 convict({...}) runs at startup with the app's schema; the flawed prototype-pollution code is in convict() itself, so it executes. Exploit conditions not met: schema keys are constants in app code. Judgement call (same rule as mongoose Schema.path)
- Exploit conditions not_plausible: schema keys are constants in app code

**56. convict 6.2.1, CVE-2026-33863 (tanem-bookshelf)** - R1 `reachable`, final `reachable`
- Function: convict load() / loadFile() / schema initialization
- Source: https://avd.aquasec.com/nvd/cve-2026-33863
- Evidence: config/index.js:107 config.loadFile(configFilePath) and :10 convict({...}) call the affected load/loadFile/schema-init paths. Exploit requires a __proto__ key in the loaded config file (deployment-controlled), not request-controlled
- R2 (reachable): convict@6.2.1 direct dependency (npm ls --omit=dev). Path 2 (schema init): app calls convict({...}) at config/index.js:10 on every startup; constructor runs normalizeSchema (src/main.js:701) and addDefaultValues (:706), which iterates Object.keys(schema._cvtProperties) and recurses or assigns c[name] (:339-349) with no __proto__/constructor/prototype check (unlike the guard at :569 from the prior fix). Missing check runs on every startup with the app's constant schema. Path 1 (load/loadFile -> overlay :356-367, also unguarded) is not executed as shipped: config/index.js:105-108 calls loadFile only if config/<env>.json exists, and config/ contains only index.js and knexfile.js. Exploit conditions: both paths take developer-controlled input (schema in code, optional local JSON file); an attacker would need write access to the code or config directory; no path from HTTP input, so not remotely exploitable.
- Exploit conditions not_plausible: needs a __proto__ key in the deployment config file, not request-controlled

**57. knex 0.21.21, CVE-2016-20018 (tanem-bookshelf)** - R1 `uncertain`, final `uncertain`
- Function: where clause handling in the knex query builder (unspecified)
- Source: https://osv.dev/vulnerability/CVE-2016-20018
- Evidence: Advisory gives no function or trigger ('can be exploited to ignore the WHERE clause'); OSV lists no fix commit, only knex issue #1227 and a third-party write-up; app passes request-derived values to knex where via bookshelf (lib/initializers/02-base-model.js:28,30; users.fetch({email}) 05-passport-local.js:17; fetch({id}), fetch({slug}), fetch({username})), so the code path runs but the vulnerable input shape is unknown

**58. semver 7.3.5, CVE-2022-25883 (tanem-bookshelf)** - R1 `not_reachable`, final `not_reachable`
- Function: semver Range parsing (new Range)
- Source: https://avd.aquasec.com/nvd/cve-2022-25883
- Evidence: semver 7.3.5 enters via bcrypt 5.0.1 -> @mapbox/node-pre-gyp 1.0.3 (npm ls); node-pre-gyp lib/util/versioning.js only calls semver.parse (lines 39, 63, 281) on constant version strings, never Range/validRange/satisfies; the ReDoS is in Range parsing; jsonwebtoken uses semver 5.7.1, a different version

**59. serve-static 1.14.2, CVE-2024-43800 (tanem-bookshelf)** - R1 `not_reachable`, final `not_reachable`
- Function: serve-static redirect handling (express.static)
- Source: https://github.com/advisories/GHSA-cm22-4g7w-348p
- Evidence: grep express.static/serve-static in app code (excluding node_modules): 0 hits; serve-static is loaded only as an express dependency and never invoked

**60. tar 6.1.0, CVE-2026-59871 (tanem-bookshelf)** - R1 `not_reachable`, final `not_reachable`
- Function: tar PAX path handling (node-tar)
- Source: https://github.com/advisories/GHSA-w8wr-v893-vjvp
- Evidence: tar 6.1.0 enters via bcrypt 5.0.1 -> @mapbox/node-pre-gyp 1.0.3 (npm ls); node-pre-gyp requires tar only in lib/install.js:16, package.js:14, testpackage.js:14 (install/package CLI commands); bcrypt uses only find at runtime; app code never requires tar

