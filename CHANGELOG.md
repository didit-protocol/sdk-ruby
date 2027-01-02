# Changelog

## [2.110.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.109.0...v2.110.0) (2027-01-02)


### API changes that can break typed code

* **spec:** `phone.assess_risk` (`POST /v3/phone/risk/`): request body `tier`: enum value "social" removed ([d891211](https://github.com/didit-protocol/sdk-ruby/commit/d891211de1bf94d54a16424682ee75624dbddb36))


### Features

* **spec:** sync API spec 2027-01-02 ([d891211](https://github.com/didit-protocol/sdk-ruby/commit/d891211de1bf94d54a16424682ee75624dbddb36))

## [2.109.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.108.0...v2.109.0) (2027-01-02)


### API changes that can break typed code

* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `id_verifications[].personal_number`: can now be null ([e5a7de6](https://github.com/didit-protocol/sdk-ruby/commit/e5a7de6af660f464021e0cfd1201bf4b4b26b2c1))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `id_verifications[].personal_number`: can now be null ([e5a7de6](https://github.com/didit-protocol/sdk-ruby/commit/e5a7de6af660f464021e0cfd1201bf4b4b26b2c1))


### Features

* **spec:** sync API spec 2027-01-02 ([e5a7de6](https://github.com/didit-protocol/sdk-ruby/commit/e5a7de6af660f464021e0cfd1201bf4b4b26b2c1))

## [2.108.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.107.0...v2.108.0) (2026-12-31)


### Features

* **spec:** sync API spec 2026-12-31 ([7d3e1ec](https://github.com/didit-protocol/sdk-ruby/commit/7d3e1eceb44f73c57559fc8a30c662fef7649cf7))

## [2.107.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.106.0...v2.107.0) (2026-12-31)


### Features

* **spec:** sync API spec 2026-12-31 ([35fb337](https://github.com/didit-protocol/sdk-ruby/commit/35fb3372a856be9da4e8b8ca9240dfac4732219a))

## [2.106.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.105.0...v2.106.0) (2026-12-30)


### Features

* **spec:** sync API spec 2026-12-30 ([48d6f1a](https://github.com/didit-protocol/sdk-ruby/commit/48d6f1afe146e4f8ba6af5a7ee1e46ce96a957a8))

## [2.105.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.104.0...v2.105.0) (2026-12-30)


### Features

* **spec:** sync API spec 2026-12-30 ([0cce4f7](https://github.com/didit-protocol/sdk-ruby/commit/0cce4f7e1cd741b98a042b0697a6e96b58600864))

## [2.104.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.103.0...v2.104.0) (2026-12-26)


### Features

* **spec:** sync API spec 2026-12-26 ([478fccd](https://github.com/didit-protocol/sdk-ruby/commit/478fccd33dabd02cfbea197c78165fb9a40c76c8))

## [2.103.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.102.0...v2.103.0) (2026-12-26)


### Features

* **webhooks:** type the wallet.alert.triggered event ([30d0b89](https://github.com/didit-protocol/sdk-ruby/commit/30d0b89682af9ddf898155ead992fbb74c158205))

## [2.102.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.101.2...v2.102.0) (2026-12-26)


### Features

* **spec:** sync API spec 2026-12-26 ([df31aeb](https://github.com/didit-protocol/sdk-ruby/commit/df31aeb893533fa95ed5909a7248b130409195a9))

## [2.101.2](https://github.com/didit-protocol/sdk-ruby/compare/v2.101.1...v2.101.2) (2026-12-26)


### Performance Improvements

* **pagination:** avoid quadratic history scans and copies ([#397](https://github.com/didit-protocol/sdk-ruby/issues/397)) ([4dcb00f](https://github.com/didit-protocol/sdk-ruby/commit/4dcb00f522eb2955519cc405695ee651ce7991b0))

## [2.101.1](https://github.com/didit-protocol/sdk-ruby/compare/v2.101.0...v2.101.1) (2026-12-26)


### Bug Fixes

* avoid mutating caller Time values during request serialization ([#395](https://github.com/didit-protocol/sdk-ruby/issues/395)) ([0dfdb32](https://github.com/didit-protocol/sdk-ruby/commit/0dfdb32c69f766d61b2bd274d6c69cf4ac85ca73))

## [2.101.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.100.0...v2.101.0) (2026-12-26)


### Features

* **spec:** sync API spec 2026-12-26 ([21ff606](https://github.com/didit-protocol/sdk-ruby/commit/21ff6067fdd16c3337c914bb6a2c60beab6b7ce4))

## [2.100.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.99.0...v2.100.0) (2026-12-26)


### API changes that can break typed code

* **spec:** `proof_of_address.verify` (`POST /v3/poa/`): response `poa.poa_parsed_address.formatted_address`: removed ([68d3e22](https://github.com/didit-protocol/sdk-ruby/commit/68d3e22a8dfea226d07fe6deed1f711f51301149))
* **spec:** `proof_of_address.verify` (`POST /v3/poa/`): response `poa.poa_parsed_address.raw_results`: removed ([68d3e22](https://github.com/didit-protocol/sdk-ruby/commit/68d3e22a8dfea226d07fe6deed1f711f51301149))


### Features

* **spec:** sync API spec 2026-12-25 ([9b2d12d](https://github.com/didit-protocol/sdk-ruby/commit/9b2d12d88e261b9874396ae40c83a8ebf99df448))
* **spec:** sync API spec 2026-12-26 ([68d3e22](https://github.com/didit-protocol/sdk-ruby/commit/68d3e22a8dfea226d07fe6deed1f711f51301149))

## [2.99.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.98.0...v2.99.0) (2026-12-25)


### Features

* **spec:** sync API spec 2026-12-25 ([1e38941](https://github.com/didit-protocol/sdk-ruby/commit/1e38941b02bcd9558e7c86ab71708de5ea23f329))

## [2.98.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.97.0...v2.98.0) (2026-12-24)


### Features

* **spec:** sync API spec 2026-12-24 ([b039e6a](https://github.com/didit-protocol/sdk-ruby/commit/b039e6a426f78489cded421814f1851f12f69bcb))

## [2.97.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.96.0...v2.97.0) (2026-12-24)


### Features

* **spec:** sync API spec 2026-12-24 ([a414793](https://github.com/didit-protocol/sdk-ruby/commit/a414793f2204a8260d5b9360205aa15cbe863dfd))

## [2.96.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.95.0...v2.96.0) (2026-12-24)


### Features

* **spec:** sync API spec 2026-12-24 ([e9ef2cb](https://github.com/didit-protocol/sdk-ruby/commit/e9ef2cb1ce461a63c48569a09a9fb2821b105cc3))

## [2.95.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.94.0...v2.95.0) (2026-12-24)


### Features

* **spec:** sync API spec 2026-12-24 ([216a842](https://github.com/didit-protocol/sdk-ruby/commit/216a8428417d0ca942a6d04c72a7d2738034d924))

## [2.94.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.93.0...v2.94.0) (2026-12-24)


### API changes that can break typed code

* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `signatures[].documents[].fields[].value_unavailable_reason`: enum value "source_empty" removed ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `signatures[].documents[].fields[].value_unavailable_reason`: enum value "source_empty" removed ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))
* **spec:** `sessions.signatures.resend` (`POST /v3/session/{sessionId}/signatures/{nodeId}/signers/{signerId}/resend/`): response `signatures[].documents[].fields[].value_unavailable_reason`: enum value "source_empty" removed ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))
* **spec:** `sessions.signatures.validate` (`POST /v3/session/{sessionId}/signatures/{nodeId}/validate/`): response `signatures[].documents[].fields[].value_unavailable_reason`: enum value "source_empty" removed ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))
* **spec:** `sessions.signatures.void` (`POST /v3/session/{sessionId}/signatures/{nodeId}/void/`): response `signatures[].documents[].fields[].value_unavailable_reason`: enum value "source_empty" removed ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))


### Features

* **spec:** sync API spec 2026-12-24 ([de5b03f](https://github.com/didit-protocol/sdk-ruby/commit/de5b03f971cb2fde3c01252d8b38569bfdd1c3fc))

## [2.93.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.92.0...v2.93.0) (2026-12-23)


### Features

* **spec:** sync API spec 2026-12-23 ([60d79b4](https://github.com/didit-protocol/sdk-ruby/commit/60d79b4aec26b5cbb7af0e5fcd5732b7face298c))

## [2.92.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.91.0...v2.92.0) (2026-12-23)


### API changes that can break typed code

* **spec:** `id_verification.verify` (`POST /v3/id-verification/`): response `id_verification.barcodes[].data_raw`: removed ([923c2fb](https://github.com/didit-protocol/sdk-ruby/commit/923c2fb94df3a4ac59df8888c0fb963c9c45d322))


### Features

* **spec:** sync API spec 2026-12-23 ([923c2fb](https://github.com/didit-protocol/sdk-ruby/commit/923c2fb94df3a4ac59df8888c0fb963c9c45d322))

## [2.91.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.90.0...v2.91.0) (2026-12-23)


### Features

* **spec:** sync API spec 2026-12-23 ([c9b610e](https://github.com/didit-protocol/sdk-ruby/commit/c9b610e1cceb25277d0ce5064246fb75d4384046))

## [2.90.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.89.0...v2.90.0) (2026-12-22)


### Features

* **spec:** sync API spec 2026-12-22 ([7310724](https://github.com/didit-protocol/sdk-ruby/commit/7310724f3e404eff39d9b217040a256dc94f6082))

## [2.89.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.88.0...v2.89.0) (2026-12-22)


### API changes that can break typed code

* **spec:** `sessions.create` (`POST /v3/session/`): response `signers[].name`: can now be null ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))
* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `signatures[].signer.name_source`: enum value "verified_id" removed ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `signatures[].signer.name_source`: enum value "verified_id" removed ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))
* **spec:** `sessions.signatures.resend` (`POST /v3/session/{sessionId}/signatures/{nodeId}/signers/{signerId}/resend/`): response `signatures[].signer.name_source`: enum value "verified_id" removed ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))
* **spec:** `sessions.signatures.validate` (`POST /v3/session/{sessionId}/signatures/{nodeId}/validate/`): response `signatures[].signer.name_source`: enum value "verified_id" removed ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))
* **spec:** `sessions.signatures.void` (`POST /v3/session/{sessionId}/signatures/{nodeId}/void/`): response `signatures[].signer.name_source`: enum value "verified_id" removed ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))


### Features

* **spec:** sync API spec 2026-12-22 ([dc86406](https://github.com/didit-protocol/sdk-ruby/commit/dc864069b40493ae3f710aefea9abd5ce9031552))
* **spec:** sync API spec 2026-12-22 ([a10a4d4](https://github.com/didit-protocol/sdk-ruby/commit/a10a4d42ed87c11892d5abffbd9372fd276d589c))

## [2.88.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.87.0...v2.88.0) (2026-12-22)


### Features

* **spec:** sync API spec 2026-12-22 ([3acda41](https://github.com/didit-protocol/sdk-ruby/commit/3acda41809a98b3d083dc39b4ee8093d4e5361ef))

## [2.87.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.86.0...v2.87.0) (2026-12-22)


### API changes that can break typed code

* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `signatures[].documents[].fields[].role`: can now be null ([010fb10](https://github.com/didit-protocol/sdk-ruby/commit/010fb10eed0ec1221390d8fabd46bd957f001c72))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `signatures[].documents[].fields[].role`: can now be null ([010fb10](https://github.com/didit-protocol/sdk-ruby/commit/010fb10eed0ec1221390d8fabd46bd957f001c72))
* **spec:** `sessions.signatures.validate` (`POST /v3/session/{sessionId}/signatures/{nodeId}/validate/`): response `signatures[].documents[].fields[].role`: can now be null ([010fb10](https://github.com/didit-protocol/sdk-ruby/commit/010fb10eed0ec1221390d8fabd46bd957f001c72))


### Features

* **spec:** sync API spec 2026-12-21 ([010fb10](https://github.com/didit-protocol/sdk-ruby/commit/010fb10eed0ec1221390d8fabd46bd957f001c72))

## [2.86.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.85.0...v2.86.0) (2026-12-21)


### Features

* **spec:** sync API spec 2026-12-21 ([49bc7dd](https://github.com/didit-protocol/sdk-ruby/commit/49bc7dd09f2b48f332c154d6e6a21eb6d124707f))

## [2.85.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.84.0...v2.85.0) (2026-12-21)


### Features

* **spec:** sync API spec 2026-12-21 ([35ab2b8](https://github.com/didit-protocol/sdk-ruby/commit/35ab2b841c661f6523708835102363f783e23ef2))

## [2.84.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.83.0...v2.84.0) (2026-12-21)


### Features

* **spec:** sync API spec 2026-12-21 ([5a415df](https://github.com/didit-protocol/sdk-ruby/commit/5a415df1f6168fd7d82cb38c5f82c8b27a89b4ba))

## [2.83.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.82.0...v2.83.0) (2026-12-20)


### API changes that can break typed code

* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `face_matches[].source_image`: can now be null ([436ace3](https://github.com/didit-protocol/sdk-ruby/commit/436ace35e99f13ceba88225ca96f774f712074eb))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `face_matches[].source_image`: can now be null ([436ace3](https://github.com/didit-protocol/sdk-ruby/commit/436ace35e99f13ceba88225ca96f774f712074eb))


### Features

* **spec:** sync API spec 2026-12-20 ([436ace3](https://github.com/didit-protocol/sdk-ruby/commit/436ace35e99f13ceba88225ca96f774f712074eb))

## [2.82.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.81.0...v2.82.0) (2026-12-20)


### API changes that can break typed code

* **spec:** `sessions.import_shared` (`POST /v3/session/import-shared/`): response `liveness_checks[].video_url`: can now be null ([6bd2c07](https://github.com/didit-protocol/sdk-ruby/commit/6bd2c07142e0136262779ae8dbb6693ae51d385d))
* **spec:** `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response `liveness_checks[].video_url`: can now be null ([6bd2c07](https://github.com/didit-protocol/sdk-ruby/commit/6bd2c07142e0136262779ae8dbb6693ae51d385d))


### Features

* **spec:** sync API spec 2026-12-20 ([9f895ed](https://github.com/didit-protocol/sdk-ruby/commit/9f895ed6a66bfda58a4074fc3c4cfd2ac832cbb6))
* **spec:** sync API spec 2026-12-20 ([6bd2c07](https://github.com/didit-protocol/sdk-ruby/commit/6bd2c07142e0136262779ae8dbb6693ae51d385d))
* **spec:** sync API spec 2026-12-20 ([2de0dae](https://github.com/didit-protocol/sdk-ruby/commit/2de0daeae5a1948e728886af7fb46b1bf44db458))

## [2.81.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.80.0...v2.81.0) (2026-12-19)


### Features

* **spec:** sync API spec 2026-12-19 ([aee3654](https://github.com/didit-protocol/sdk-ruby/commit/aee365454af81e8be67a6b3de18ef2c04dc08f3e))

## [2.80.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.79.0...v2.80.0) (2026-12-19)


### Features

* **spec:** sync API spec 2026-12-19 ([330825b](https://github.com/didit-protocol/sdk-ruby/commit/330825b1adef3698bafc72e925cb199ca20320de))

## [2.79.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.78.0...v2.79.0) (2026-12-18)


### Features

* **spec:** sync API spec 2026-12-18 ([3288c06](https://github.com/didit-protocol/sdk-ruby/commit/3288c06c7dcba0f510881f31e63cfaea55bc7052))

## [2.78.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.77.0...v2.78.0) (2026-12-18)


### Features

* **spec:** sync API spec 2026-12-18 ([c12c81f](https://github.com/didit-protocol/sdk-ruby/commit/c12c81fda63ab1f936948ccce91af90d787f3b36))

## [2.77.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.76.0...v2.77.0) (2026-12-17)


### Features

* **spec:** sync API spec 2026-12-17 ([88ef2d9](https://github.com/didit-protocol/sdk-ruby/commit/88ef2d93a714633a60e347dfa26cfadd3ea018b3))

## [2.76.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.75.0...v2.76.0) (2026-12-17)


### Features

* **spec:** sync API spec 2026-12-17 ([6f5b745](https://github.com/didit-protocol/sdk-ruby/commit/6f5b7457978ce44046807dfa10bea62046949ebb))
* **webhooks:** read connection_ids from bank.link events ([64ac07f](https://github.com/didit-protocol/sdk-ruby/commit/64ac07f28babc11f8093e4a81c23844b8a915ba2))
* **webhooks:** read connection_ids from bank.link events ([e8d345d](https://github.com/didit-protocol/sdk-ruby/commit/e8d345d0fb51f22254f083352fab0d499fa55cc1))

## [2.75.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.74.0...v2.75.0) (2026-12-16)


### Features

* **spec:** sync API spec 2026-12-16 ([9d7b38d](https://github.com/didit-protocol/sdk-ruby/commit/9d7b38d3e0e0203c8567b05e07ff0a8cead519ac))

## [2.74.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.73.0...v2.74.0) (2026-12-16)


### Features

* **spec:** sync API spec 2026-12-16 ([2183e9a](https://github.com/didit-protocol/sdk-ruby/commit/2183e9ac1b07c4e8e6144900aab231cb4d07e47d))

## [2.73.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.72.0...v2.73.0) (2026-12-14)


### Features

* **spec:** sync API spec 2026-12-14 ([ba9fdf5](https://github.com/didit-protocol/sdk-ruby/commit/ba9fdf5cb994edf557a178a433887931f6933e8c))

## [2.72.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.71.0...v2.72.0) (2026-12-12)


### Features

* **spec:** sync API spec 2026-12-12 ([b595b0a](https://github.com/didit-protocol/sdk-ruby/commit/b595b0a7beb6aeb17eb377afa5debef84aa5f6da))

## [2.71.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.70.0...v2.71.0) (2026-12-12)


### Features

* **spec:** sync API spec 2026-12-12 ([fbd7e15](https://github.com/didit-protocol/sdk-ruby/commit/fbd7e153891c1023acb48441281750d0898a4bce))

## [2.70.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.69.0...v2.70.0) (2026-12-11)


### Features

* **spec:** sync API spec 2026-12-11 ([58e2385](https://github.com/didit-protocol/sdk-ruby/commit/58e2385ce966a3d9536d7e4a4053584b73174155))

## [2.69.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.68.0...v2.69.0) (2026-12-10)


### Features

* **webhooks:** type alert webhooks and verify their signatures ([9d8190e](https://github.com/didit-protocol/sdk-ruby/commit/9d8190e032f87090f4adbdd55424ad10bacfc417))

## [2.68.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.67.0...v2.68.0) (2026-12-10)


### Features

* **spec:** sync API spec 2026-12-10 ([49f1714](https://github.com/didit-protocol/sdk-ruby/commit/49f1714f2d8e175c70c39b4b9227a7ff6e701e2f))

## [2.67.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.66.0...v2.67.0) (2026-12-08)


### Features

* **spec:** sync API spec 2026-12-08 ([b8d66f0](https://github.com/didit-protocol/sdk-ruby/commit/b8d66f04801956909a30bda23f65b3616b9266b0))
* **spec:** sync API spec 2026-12-08 ([ea6f621](https://github.com/didit-protocol/sdk-ruby/commit/ea6f6210ce30e6f235a8f05623a8406de78f74c6))

## [2.66.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.65.0...v2.66.0) (2026-12-08)


### Features

* **spec:** sync API spec 2026-12-08 ([07a83f1](https://github.com/didit-protocol/sdk-ruby/commit/07a83f1f7be1a57b65c97fc2adf190015ecbcf93))

## [2.65.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.64.0...v2.65.0) (2026-12-06)


### Features

* **spec:** sync API spec 2026-12-06 ([0d8c4c9](https://github.com/didit-protocol/sdk-ruby/commit/0d8c4c9e4a72a7c6fcde4ec15c5123d20a37bd77))

## [2.64.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.63.0...v2.64.0) (2026-12-06)


### Features

* **spec:** sync API spec 2026-12-06 ([46e2902](https://github.com/didit-protocol/sdk-ruby/commit/46e2902e5f5d4b01bbc0d1702b309210d76f305a))

## [2.63.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.62.0...v2.63.0) (2026-12-06)


### Features

* **spec:** sync API spec 2026-12-06 ([1e8f180](https://github.com/didit-protocol/sdk-ruby/commit/1e8f1806c549643f7a2e53d770031af29e2b3ba7))

## [2.62.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.61.0...v2.62.0) (2026-12-01)


### Features

* **spec:** sync API spec 2026-12-01 ([02e9c15](https://github.com/didit-protocol/sdk-ruby/commit/02e9c154ee88b2921bf37217183b0070fbed9e46))

## [2.61.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.60.0...v2.61.0) (2026-11-30)


### Features

* **spec:** sync API spec 2026-11-30 ([c6c4247](https://github.com/didit-protocol/sdk-ruby/commit/c6c42475c29d83452c90056ff1528dc667a5318e))

## [2.60.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.59.0...v2.60.0) (2026-11-29)


### Features

* **spec:** sync API spec 2026-11-29 ([ddccb92](https://github.com/didit-protocol/sdk-ruby/commit/ddccb92549c9bc6e17902bb9605a37aee1536c7c))

## [2.59.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.58.0...v2.59.0) (2026-11-28)


### Features

* **spec:** sync API spec 2026-11-28 ([b19dbc7](https://github.com/didit-protocol/sdk-ruby/commit/b19dbc708997943569b74e97410238f4f1e375b2))

## [2.58.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.57.0...v2.58.0) (2026-11-28)


### Features

* **spec:** sync API spec 2026-11-28 ([c2a6411](https://github.com/didit-protocol/sdk-ruby/commit/c2a6411f33ce70175e4b1c8d9a91a39153bfb766))

## [2.57.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.56.0...v2.57.0) (2026-11-28)


### Features

* **spec:** sync API spec 2026-11-28 ([965b362](https://github.com/didit-protocol/sdk-ruby/commit/965b362a8a908ba09eece9a3817a33bc82b46681))

## [2.56.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.55.0...v2.56.0) (2026-11-27)


### Features

* **spec:** sync API spec 2026-11-27 ([6ec48c0](https://github.com/didit-protocol/sdk-ruby/commit/6ec48c0962ca22713f3fe77382446d4a24af2c63))

## [2.55.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.54.0...v2.55.0) (2026-11-26)


### Features

* **spec:** sync API spec 2026-11-26 ([b2015af](https://github.com/didit-protocol/sdk-ruby/commit/b2015afa18be53c62ac7dba65954cc3238637849))

## [2.54.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.53.0...v2.54.0) (2026-11-26)


### Features

* **spec:** sync API spec 2026-11-26 ([269d29e](https://github.com/didit-protocol/sdk-ruby/commit/269d29eee0a1b593cf201f7c2885af1daab37874))

## [2.53.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.52.0...v2.53.0) (2026-11-25)


### API changes that can break typed code

* **spec:** `sandbox.list_scenarios` (`GET /v1/sandbox/scenarios/`): response `sample_identity.documents[].document_name`: removed ([94f197d](https://github.com/didit-protocol/sdk-ruby/commit/94f197d934d9c3da8f85b72ca47dda62f59674dc))
* **spec:** `sessions.batch_delete` (`POST /v3/sessions/delete/`): request body `filter_document_name`: removed ([94f197d](https://github.com/didit-protocol/sdk-ruby/commit/94f197d934d9c3da8f85b72ca47dda62f59674dc))
* **spec:** `sessions.list` (`GET /v3/sessions/`): query parameter `document_name`: removed ([94f197d](https://github.com/didit-protocol/sdk-ruby/commit/94f197d934d9c3da8f85b72ca47dda62f59674dc))


### Features

* **spec:** sync API spec 2026-11-25 ([94f197d](https://github.com/didit-protocol/sdk-ruby/commit/94f197d934d9c3da8f85b72ca47dda62f59674dc))

## [2.52.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.51.0...v2.52.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([5cbba3d](https://github.com/didit-protocol/sdk-ruby/commit/5cbba3d4fb83c6c2958d9d535529db04358e75ce))

## [2.51.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.50.0...v2.51.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([a88f1fe](https://github.com/didit-protocol/sdk-ruby/commit/a88f1fe80fee2300b98ded6682a55ae6829b2483))

## [2.50.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.49.0...v2.50.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([6acf0d1](https://github.com/didit-protocol/sdk-ruby/commit/6acf0d1c5e84623b793d52584c13499e274a238b))

## [2.49.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.48.0...v2.49.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([ea50c53](https://github.com/didit-protocol/sdk-ruby/commit/ea50c53e751b49f04bd8ee875b41524c5f8a288c))

## [2.48.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.47.0...v2.48.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([5cf2abc](https://github.com/didit-protocol/sdk-ruby/commit/5cf2abc2d0c8a83f4dfe5f69ac6836af6e9a45a0))

## [2.47.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.46.0...v2.47.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([517cfb9](https://github.com/didit-protocol/sdk-ruby/commit/517cfb9e61f300ff7de082bd270e2807821d2413))

## [2.46.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.45.0...v2.46.0) (2026-11-25)


### Features

* **spec:** sync API spec 2026-11-25 ([7f7a512](https://github.com/didit-protocol/sdk-ruby/commit/7f7a5127066835a7828ef90d52821315c99cd1c0))

## [2.45.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.44.0...v2.45.0) (2026-11-25)


### Features

* **webhooks:** Bank link and connection event fields (renews_connection_id, ends_at, unpaid) in the hand-written webhook events [sdk-ruby ([#159](https://github.com/didit-protocol/sdk-ruby/issues/159)) ([9af5ba1](https://github.com/didit-protocol/sdk-ruby/commit/9af5ba103405479cbae3a5ac47b439e13cfb6f56))

## [2.44.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.43.0...v2.44.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([97ae584](https://github.com/didit-protocol/sdk-ruby/commit/97ae584d29072a431becfa6ec47b34058d8ed262))
* **spec:** sync API spec 2026-11-24 ([7ae9068](https://github.com/didit-protocol/sdk-ruby/commit/7ae90683ea7f654fbbcb7e2d7a5d0c2d618cdc49))

## [2.43.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.42.0...v2.43.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([8511d34](https://github.com/didit-protocol/sdk-ruby/commit/8511d341ba81508f1d83aa6992dcdd1efe6776fd))

## [2.42.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.41.0...v2.42.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([239a1ca](https://github.com/didit-protocol/sdk-ruby/commit/239a1caf42712e21885296e97169816391d79a72))

## [2.41.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.40.0...v2.41.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([7048edc](https://github.com/didit-protocol/sdk-ruby/commit/7048edcd4727b0afec6407fd2ee2b61e59688119))

## [2.40.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.39.0...v2.40.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([3ef05f2](https://github.com/didit-protocol/sdk-ruby/commit/3ef05f25b0f55d0d870ca4680d8c9fb071feab25))

## [2.39.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.38.0...v2.39.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([a114012](https://github.com/didit-protocol/sdk-ruby/commit/a1140122351d4db2076d974dc999e750a5753005))
* **spec:** sync API spec 2026-11-24 ([f4b09e0](https://github.com/didit-protocol/sdk-ruby/commit/f4b09e02b4a04bb86642d6633f1592a7aba154a2))

## [2.38.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.37.0...v2.38.0) (2026-11-24)


### Features

* **spec:** sync API spec 2026-11-24 ([67a6665](https://github.com/didit-protocol/sdk-ruby/commit/67a6665956927d6556b5327c407235018a8cf23e))

## [2.37.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.36.0...v2.37.0) (2026-11-24)


### API changes that can break typed code

* **spec:** `phone.factors.create` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.factors.delete` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.factors.list` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.factors.retrieve` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.factors.update` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.network.registrations.create` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.network.registrations.list` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.network.registrations.retrieve` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.network.registrations.test_numbers.create` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.network.registrations.test_numbers.delete` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.sdk_keys.create` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.sdk_keys.list` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.sdk_keys.revoke` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.sdk_keys.rotate` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.silent.coverage` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.silent.eligibility` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.silent.registrations.create` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))
* **spec:** `phone.silent.registrations.retrieve` is deleted: it was deprecated since 2.35.0 and kept through version 2.36.0 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))


### Features

* **spec:** sync API spec 2026-11-24 ([53a66d6](https://github.com/didit-protocol/sdk-ruby/commit/53a66d631f5ecd4111dc34580bdd16a084cc8391))

## [2.36.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.35.0...v2.36.0) (2026-11-23)


### API changes that can break typed code

* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body `code`: now required ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body `factor_id`: removed ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body `phone_number`: now required ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body: type changed from any to object ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body: type changed: 1 anyOf variant(s) removed ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): response `status`: no longer always present ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.check_code` (`POST /v3/phone/check/`): response: type changed: 1 oneOf variant(s) removed ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.factors.create` (`POST /v3/phone/factors/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.factors.delete` (`DELETE /v3/phone/factors/{factor_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.factors.list` (`GET /v3/phone/factors/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.factors.retrieve` (`GET /v3/phone/factors/{factor_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.factors.update` (`PATCH /v3/phone/factors/{factor_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.network.registrations.create` (`POST /v3/phone/network/registrations/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.network.registrations.list` (`GET /v3/phone/network/registrations/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.network.registrations.retrieve` (`GET /v3/phone/network/registrations/{registration_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.network.registrations.test_numbers.create` (`POST /v3/phone/network/registrations/{registration_id}/test-numbers/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.network.registrations.test_numbers.delete` (`DELETE /v3/phone/network/registrations/{registration_id}/test-numbers/{phone_number}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.sdk_keys.create` (`POST /v3/phone/sdk-keys/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.sdk_keys.list` (`GET /v3/phone/sdk-keys/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.sdk_keys.revoke` (`DELETE /v3/phone/sdk-keys/{key_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.sdk_keys.rotate` (`POST /v3/phone/sdk-keys/{key_id}/rotate/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.silent.coverage` (`GET /v3/phone/silent/coverage/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.silent.eligibility` (`POST /v3/phone/silent/eligibility/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.silent.registrations.create` (`POST /v3/phone/silent/registrations/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))
* **spec:** `phone.silent.registrations.retrieve` (`GET /v3/phone/silent/registrations/{registration_id}/`) was removed upstream; the method is deprecated and kept through version 2.36.0 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))


### Features

* **spec:** sync API spec 2026-11-23 ([205e062](https://github.com/didit-protocol/sdk-ruby/commit/205e0624750809cc5ac62a8e82d52579e918896c))

## [2.35.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.34.0...v2.35.0) (2026-11-23)


### API changes that can break typed code

* **spec:** `phone.check_code` (`POST /v3/phone/check/`): request body `(anyOf 1)`: type changed from object to any ([d50a148](https://github.com/didit-protocol/sdk-ruby/commit/d50a1481e1e5772c2ab871209d5d1a7707dbad9c))


### Features

* **spec:** sync API spec 2026-11-23 ([d50a148](https://github.com/didit-protocol/sdk-ruby/commit/d50a1481e1e5772c2ab871209d5d1a7707dbad9c))

## [2.34.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.33.0...v2.34.0) (2026-11-23)


### Features

* **spec:** sync API spec 2026-11-23 ([f7298bb](https://github.com/didit-protocol/sdk-ruby/commit/f7298bbf9ded092032702987febc4cac478c539d))

## [2.33.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.32.0...v2.33.0) (2026-11-23)


### Features

* **spec:** sync API spec 2026-11-23 ([c6974d8](https://github.com/didit-protocol/sdk-ruby/commit/c6974d882e15c5cd686497386a543fdff3269a48))
* **spec:** sync API spec 2026-11-23 ([2f3aada](https://github.com/didit-protocol/sdk-ruby/commit/2f3aada196817eeb6bff71fdfba6a93e9c256cf1))

## [2.32.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.31.0...v2.32.0) (2026-11-23)


### Features

* **bank:** Bank data operations and typed bank.* webhook events ([#111](https://github.com/didit-protocol/sdk-ruby/issues/111)) ([a784b44](https://github.com/didit-protocol/sdk-ruby/commit/a784b44b5c55a27033b124122868f2b882f1f42b))

## [2.31.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.30.0...v2.31.0) (2026-11-22)


### Features

* **spec:** sync API spec 2026-11-22 ([326263f](https://github.com/didit-protocol/sdk-ruby/commit/326263fc429c237e2424cb0d417fdb0b223c8cf5))

## [2.30.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.29.0...v2.30.0) (2026-11-22)


### Features

* **spec:** sync API spec 2026-11-22 ([25908ef](https://github.com/didit-protocol/sdk-ruby/commit/25908ef35bcfd60bbaf2beaf7b9679d923bfdb81))

## [2.29.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.28.0...v2.29.0) (2026-11-22)


### Features

* **spec:** sync API spec 2026-11-21 ([de93ce0](https://github.com/didit-protocol/sdk-ruby/commit/de93ce0fc01b16c62fce4398dbff2db4f590c1bd))

## [2.28.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.27.0...v2.28.0) (2026-11-21)


### Features

* **spec:** sync API spec 2026-11-21 ([e6208b6](https://github.com/didit-protocol/sdk-ruby/commit/e6208b6bfbceaed761e316df59afcbcc14248ab3))

## [2.27.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.26.0...v2.27.0) (2026-11-21)


### Features

* **spec:** sync API spec 2026-11-21 ([f3d083c](https://github.com/didit-protocol/sdk-ruby/commit/f3d083ce52ac26c859b01102c0c2a0e1089d477f))

## [2.26.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.25.0...v2.26.0) (2026-11-20)


### Features

* **spec:** sync API spec 2026-11-20 ([7f9d7d3](https://github.com/didit-protocol/sdk-ruby/commit/7f9d7d39268c61adfe4c412988f66ce1975c6d1c))

## [2.25.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.24.0...v2.25.0) (2026-11-19)


### Features

* **spec:** sync API spec 2026-11-19 ([2f95636](https://github.com/didit-protocol/sdk-ruby/commit/2f956364b31e6cdd7d597d0d71d5e9dbce6f3e27))

## [2.24.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.23.0...v2.24.0) (2026-11-19)


### Features

* **spec:** sync API spec 2026-11-19 ([209be07](https://github.com/didit-protocol/sdk-ruby/commit/209be0759278e7e51f85e44dd37643c9eb75aa62))

## [2.23.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.22.0...v2.23.0) (2026-11-18)


### Features

* **spec:** sync API spec 2026-11-18 ([1e1a874](https://github.com/didit-protocol/sdk-ruby/commit/1e1a8744eea5d6c41aee393069cde02d010a5cc2))

## [2.22.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.21.0...v2.22.0) (2026-11-17)


### Features

* **spec:** sync API spec 2026-11-17 ([3abf3c0](https://github.com/didit-protocol/sdk-ruby/commit/3abf3c0105f0944286da82f696c96fdd67b36e1b))

## [2.21.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.20.1...v2.21.0) (2026-11-16)


### Features

* **spec:** sync API spec 2026-11-16 ([9707b1a](https://github.com/didit-protocol/sdk-ruby/commit/9707b1a28fa5956410780210a0849ba7ba051a1a))

## [2.20.1](https://github.com/didit-protocol/sdk-ruby/compare/v2.20.0...v2.20.1) (2026-11-14)


### Bug Fixes

* refuse an idempotency key that is not printable ASCII before any request ([#81](https://github.com/didit-protocol/sdk-ruby/issues/81)) ([dd351a8](https://github.com/didit-protocol/sdk-ruby/commit/dd351a8e93803fcec2bf70c341291025296c0255))

## [2.20.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.19.0...v2.20.0) (2026-11-14)


### Features

* per-request idempotency key ([#66](https://github.com/didit-protocol/sdk-ruby/issues/66)) ([896586c](https://github.com/didit-protocol/sdk-ruby/commit/896586c7083049d43ebf0b27b7d39cf5623ab36d))

## [2.19.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.18.0...v2.19.0) (2026-11-14)


### Features

* **spec:** sync API spec 2026-11-14 ([88cf3be](https://github.com/didit-protocol/sdk-ruby/commit/88cf3bed69ba504cb2351743b0891fbfdb6812d6))

## [2.18.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.17.0...v2.18.0) (2026-11-14)


### Features

* **spec:** sync API spec 2026-11-14 ([a41816c](https://github.com/didit-protocol/sdk-ruby/commit/a41816ce714e8b0098160b123a1d5a9bee43cd98))
* **spec:** sync API spec 2026-11-14 ([6f7bb35](https://github.com/didit-protocol/sdk-ruby/commit/6f7bb35a3d869d4bbe17608c5088033348d89a90))

## [2.17.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.16.0...v2.17.0) (2026-11-14)


### API changes that can break typed code

* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.networks.retrieve` (`GET /v3/travel-rule/networks/`): response `networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.retrieve_settings` (`GET /v3/travel-rule/settings/`): response `networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.update_settings` (`PUT /v3/travel-rule/settings/`): response `networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.claim` (`POST /v3/travel-rule/workspace/claim/`): response `settings.networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.confirm_domain` (`POST /v3/travel-rule/workspace/domain/confirm/`): response `settings.networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.enable_billing` (`POST /v3/travel-rule/workspace/billing/`): response `settings.networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.get` (`GET /v3/travel-rule/workspace/`): response `settings.networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.gtr.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.sygna.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.trust.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.connected`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.platform_available`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.reason`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.routed_30d`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.state`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))
* **spec:** `travel_rule.workspace.verify_domain_dns` (`POST /v3/travel-rule/workspace/domain/dns/`): response `settings.networks.verifyvasp.vasps_reachable`: can now be null ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))


### Features

* **spec:** sync API spec 2026-11-14 ([3092600](https://github.com/didit-protocol/sdk-ruby/commit/3092600a4ff3780aa894a416d740646d4faeb709))

## [2.16.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.15.0...v2.16.0) (2026-11-13)


### Features

* **spec:** sync API spec 2026-11-13 ([06b3c4d](https://github.com/didit-protocol/sdk-ruby/commit/06b3c4d2507ca40ee8b02adcb53340e46af34cd5))

## [2.15.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.14.0...v2.15.0) (2026-11-13)


### Features

* **spec:** sync API spec 2026-11-13 ([9668e12](https://github.com/didit-protocol/sdk-ruby/commit/9668e1273ce001ec5208334bf1fa1fd61f9ebe51))

## [2.14.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.13.1...v2.14.0) (2026-11-12)


### API changes that can break typed code

* **spec:** `cases.blueprints.publish` (`POST /v3/organization/{organization_id}/application/{application_id}/cases/blueprints/{blueprint_uuid}/publish/`): response `content_config`: type changed from any to object ([f28c0c9](https://github.com/didit-protocol/sdk-ruby/commit/f28c0c91f98e2d6081605397792d6af844c0939b))
* **spec:** `cases.create` (`POST /v3/organization/{organization_id}/application/{application_id}/cases/`): request body `links[].entity_type`: added (required) ([f28c0c9](https://github.com/didit-protocol/sdk-ruby/commit/f28c0c91f98e2d6081605397792d6af844c0939b))
* **spec:** `cases.create` (`POST /v3/organization/{organization_id}/application/{application_id}/cases/`): request body `links[].entity_uuid`: added (required) ([f28c0c9](https://github.com/didit-protocol/sdk-ruby/commit/f28c0c91f98e2d6081605397792d6af844c0939b))


### Features

* **spec:** sync API spec 2026-11-12 ([f28c0c9](https://github.com/didit-protocol/sdk-ruby/commit/f28c0c91f98e2d6081605397792d6af844c0939b))

## [2.13.1](https://github.com/didit-protocol/sdk-ruby/compare/v2.13.0...v2.13.1) (2026-11-12)


### Bug Fixes

* **authentication:** a body nested past the depth limit is not JSON ([c0cb38e](https://github.com/didit-protocol/sdk-ruby/commit/c0cb38edf6f8302c640bfac2bac2e8191b3c123f))
* **authentication:** a failure to encode a consent request has a fixed message ([2f2bdb7](https://github.com/didit-protocol/sdk-ruby/commit/2f2bdb7302fb6b56db5b1b29cd90cf447ef588a5))
* **authentication:** a malformed 2xx consent error keeps no parser exception as its cause ([e9cad91](https://github.com/didit-protocol/sdk-ruby/commit/e9cad918b725708f14ee37f5f07922ab78d074be))
* **authentication:** a malformed 2xx consent message reads the content type from the sanitized response ([fa0e897](https://github.com/didit-protocol/sdk-ruby/commit/fa0e897c76d810f473b2f4c69cd6025883ba1ce5))
* **authentication:** collect consent secrets from the JSON the request carries ([ada5949](https://github.com/didit-protocol/sdk-ruby/commit/ada5949ad9afd041cbf8f2766e5889f66600dae7))
* **authentication:** read consent secrets from the bytes that were sent ([02a0be4](https://github.com/didit-protocol/sdk-ruby/commit/02a0be4ef2688595a66aeda5f03e512f20109b94))
* **authentication:** redact every string of the consent assertion from errors ([c1ed630](https://github.com/didit-protocol/sdk-ruby/commit/c1ed63076c21fd9a66939045b026bb68592ad580))
* **authentication:** redact the parsed agent-consent response, not its raw text ([9d8dfef](https://github.com/didit-protocol/sdk-ruby/commit/9d8dfef87e9c2d2f5433551b75de28a98608cd1b))
* **authentication:** sanitize the whole consent response once on receipt ([d7f875d](https://github.com/didit-protocol/sdk-ruby/commit/d7f875deabe3cb4a0311ced9d6bf416a4c7ef19d))
* **authentication:** successful consent responses reach the caller unchanged; fold header-name case ([9becd6d](https://github.com/didit-protocol/sdk-ruby/commit/9becd6d166d122deeec244248890a0a4f5c8b847))
* **authentication:** the approval-options call encodes through the same fixed-message wrapper ([570043e](https://github.com/didit-protocol/sdk-ruby/commit/570043e36c63e494708c2f7cc8ab0ae412633c1f))
* **authentication:** treat only assertion strings of 16+ characters as secrets ([e072900](https://github.com/didit-protocol/sdk-ruby/commit/e072900a01bb52e865159ef88811c2398bd442e2))
* **authentication:** withhold transport causes, redact empty bodies, headers and request id, keep safe key names ([d966dc2](https://github.com/didit-protocol/sdk-ruby/commit/d966dc27fe9dcc0909446272961258cdb22178fb))

## [2.13.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.12.0...v2.13.0) (2026-11-11)


### Features

* **spec:** sync API spec 2026-11-11 ([918c23f](https://github.com/didit-protocol/sdk-ruby/commit/918c23f87009d9d61c568fc270fd97a17b0aa2b0))

## [2.12.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.11.0...v2.12.0) (2026-11-11)


### Features

* **spec:** sync API spec 2026-11-11 ([99ec1de](https://github.com/didit-protocol/sdk-ruby/commit/99ec1de70b9b7741f5c3fce5e423b55d8e34d86e))

## [2.11.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.10.0...v2.11.0) (2026-11-11)


### Features

* **spec:** sync API spec 2026-11-11 ([8583597](https://github.com/didit-protocol/sdk-ruby/commit/85835972757c41b3b5064740c5b70d8da5633404))
* **spec:** sync API spec 2026-11-11 ([cc2310f](https://github.com/didit-protocol/sdk-ruby/commit/cc2310fc48ddd062481703c4760227fe31105105))
* **spec:** sync API spec 2026-11-11 ([dd254dc](https://github.com/didit-protocol/sdk-ruby/commit/dd254dc3c4d46b601b6e64669f452216fc3a1115))
* **spec:** sync API spec 2026-11-11 ([7c675d5](https://github.com/didit-protocol/sdk-ruby/commit/7c675d5ed4adbdb6443bb765bdd2fb164004a907))
* **spec:** sync API spec 2026-11-11 ([4e1b076](https://github.com/didit-protocol/sdk-ruby/commit/4e1b07650dfc74f5ad69dfb7668051e76af0c31d))

## [2.10.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.9.0...v2.10.0) (2026-11-11)


### Features

* **spec:** sync API spec 2026-11-11 ([f2e8649](https://github.com/didit-protocol/sdk-ruby/commit/f2e8649be2f8bee51ee031917d56ad4a2d31d345))

## [2.9.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.8.0...v2.9.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([96b48e5](https://github.com/didit-protocol/sdk-ruby/commit/96b48e595d53fda32caf3853e73782bf6a580769))

## [2.8.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.7.0...v2.8.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([b109fe6](https://github.com/didit-protocol/sdk-ruby/commit/b109fe66dfe21bdb989af8df44011ef0bcb9027b))

## [2.7.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.6.0...v2.7.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([e0fd230](https://github.com/didit-protocol/sdk-ruby/commit/e0fd2304137818d95f794b3cff42ddb8c405ca0e))

## [2.6.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.5.0...v2.6.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([bd9dcb0](https://github.com/didit-protocol/sdk-ruby/commit/bd9dcb09fe8a2ae28e0c9fc16fdd0d9f168fa9ac))

## [2.5.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.4.0...v2.5.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([8d93d58](https://github.com/didit-protocol/sdk-ruby/commit/8d93d5847af771aeaac516b40c20b51913ed5f7b))

## [2.4.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.3.0...v2.4.0) (2026-11-10)


### Features

* **spec:** sync API spec 2026-11-10 ([3d9140b](https://github.com/didit-protocol/sdk-ruby/commit/3d9140b30d257e4a40b96de5fbf36b4b218ae0b6))

## [2.3.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.2.0...v2.3.0) (2026-11-09)


### Features

* **spec:** sync API spec 2026-11-09 ([d585311](https://github.com/didit-protocol/sdk-ruby/commit/d58531172dd529b501fdd2071f4b764dec2ca7b7))

## [2.2.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.1.2...v2.2.0) (2026-11-09)


### Features

* **spec:** sync API spec 2026-11-09 ([588db3d](https://github.com/didit-protocol/sdk-ruby/commit/588db3d2b4ed0e1ef0e141d1b52ec20fa7feb28b))

## [2.1.2](https://github.com/didit-protocol/sdk-ruby/compare/v2.1.1...v2.1.2) (2026-11-07)


### API Spec Updates

* **spec:** sync API spec 2026-11-07 ([2a75a53](https://github.com/didit-protocol/sdk-ruby/commit/2a75a5351502a982285b2588f9c95d696ececb0c))
* **spec:** sync API spec 2026-11-07 ([d8b0851](https://github.com/didit-protocol/sdk-ruby/commit/d8b08515b4c0b773f0f5003c8f4cd9eb41558632))

## [2.1.1](https://github.com/didit-protocol/sdk-ruby/compare/v2.1.0...v2.1.1) (2026-11-06)


### API Spec Updates

* **spec:** sync API spec 2026-11-06 ([f8f754d](https://github.com/didit-protocol/sdk-ruby/commit/f8f754de2ebf64b106e4d4936243e2f72d39f0f1))
* **spec:** sync API spec 2026-11-06 ([92a13b6](https://github.com/didit-protocol/sdk-ruby/commit/92a13b6bce036a7100e46cc51d3c6fa95d9ca729))

## [2.1.0](https://github.com/didit-protocol/sdk-ruby/compare/v2.0.0...v2.1.0) (2026-11-05)


### Features

* **spec:** sync API spec 2026-11-05 (application data location) ([97b7d9c](https://github.com/didit-protocol/sdk-ruby/commit/97b7d9c8568a18f0712050e0f75d1353c78f9ce9))

## [2.0.0](https://github.com/didit-protocol/sdk-ruby/compare/v1.0.1...v2.0.0) (2026-11-05)


### ⚠ BREAKING CHANGES

* **spec:** the API spec sync changes the SDK surface.
    - `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response 200 `signatures[].confirmation.channel`: can now be null
    - `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response 200 `registry_checks[].company.registry_data`: can now be null
    - `sessions.retrieve_decision` (`GET /v3/session/{sessionId}/decision/`): response 200 `registry_checks[].ownership_structure`: can now be null
    - `email.assess_risk` (`POST /v3/email/risk/`): response 200 `email.email_intelligence.reason_codes[]`: type changed from string to object
    - `kyb.select` (`POST /v3/kyb/select/`): response 200 `kyb_registry.registry_data`: can now be null
    - `kyb.list_shareholders` (`POST /v3/kyb/shareholders/`): response 200 `kyb_registry.registry_data`: can now be null
    - `kyb.list_ubos` (`POST /v3/kyb/ubo/`): response 200 `kyb_registry.registry_data`: can now be null
    - `phone.assess_risk` (`POST /v3/phone/risk/`): response 200 `phone.phone_intelligence.reason_codes[]`: type changed from string to object
    - `sessions.import_shared` (`POST /v3/session/import-shared/`): response 201 `signatures[].confirmation.channel`: can now be null
    - `sessions.import_shared` (`POST /v3/session/import-shared/`): response 201 `registry_checks[].company.registry_data`: can now be null
    - `sessions.import_shared` (`POST /v3/session/import-shared/`): response 201 `registry_checks[].ownership_structure`: can now be null
    - `sessions.signatures.validate` (`POST /v3/session/{sessionId}/signatures/{nodeId}/validate/`): response 200 `signatures[].confirmation.channel`: can now be null

### API Spec Updates

* **spec:** sync API spec 2026-11-04 ([5299349](https://github.com/didit-protocol/sdk-ruby/commit/529934919db87731a0d4f4eec5d51e8fd627cac0))
* **spec:** sync API spec 2026-11-04 ([7282245](https://github.com/didit-protocol/sdk-ruby/commit/72822454ca1e4b130fe37d403ef6958ac4701433))
* **spec:** sync API spec 2026-11-05 ([ced5cdf](https://github.com/didit-protocol/sdk-ruby/commit/ced5cdf2388483c754c2d0ecc137be3fa4c15421))
* **spec:** sync API spec 2026-11-05 ([d0444ca](https://github.com/didit-protocol/sdk-ruby/commit/d0444caa414fe0cd5404e4241d9e57081adcb07e))

## [1.0.1](https://github.com/didit-protocol/sdk-ruby/compare/v1.0.0...v1.0.1) (2026-10-29)


### Miscellaneous Chores

* release 1.0.1 ([2fc666a](https://github.com/didit-protocol/sdk-ruby/commit/2fc666aabf3f664137341bd05590c44060117632))

## [1.0.0](https://github.com/didit-protocol/sdk-ruby/compare/v0.1.0...v1.0.0) (2026-10-29)


### ⚠ BREAKING CHANGES

* **spec:** the API spec sync changes the SDK surface (nullable fields, removed fields, account.organizations.list returns a page, the session decision response is the SessionDecision component).

### Features

* add bank.account_check (POST /v3/bank/account-check/) and bank_verifications on the decision ([de3a7b8](https://github.com/didit-protocol/sdk-ruby/commit/de3a7b85d29409df6e8a4eeef793c4fbe00a0904))
* **spec:** sync API spec 2026-10-23 ([#4](https://github.com/didit-protocol/sdk-ruby/issues/4)) ([ce9061c](https://github.com/didit-protocol/sdk-ruby/commit/ce9061c3056274319f5ab9325dba5c8439cc048a))
* **spec:** sync API spec 2026-10-27 ([#13](https://github.com/didit-protocol/sdk-ruby/issues/13)) ([a7ab2a9](https://github.com/didit-protocol/sdk-ruby/commit/a7ab2a9624d64dfda1c3fa2fb03cd93605523fee))


### API Spec Updates

* **spec:** sync API spec 2026-10-25 ([#8](https://github.com/didit-protocol/sdk-ruby/issues/8)) ([2e941a5](https://github.com/didit-protocol/sdk-ruby/commit/2e941a58a29b950f066e9d879f77342a715e9cae))
* **spec:** sync API spec 2026-10-29 ([#15](https://github.com/didit-protocol/sdk-ruby/issues/15)) ([468dbfc](https://github.com/didit-protocol/sdk-ruby/commit/468dbfc3137c4a84021ce1f51a04c2a689b668bd))


### Miscellaneous Chores

* release 1.0.0 ([b183cb4](https://github.com/didit-protocol/sdk-ruby/commit/b183cb463fc00c66d15ab6403f2ecb79c58b49a5))
