# Third-party notices

Jugaad bundles these skills in `jugaad/vendor/`. Each folder holds an unmodified copy of the
upstream `SKILL.md` and the upstream license. When Jugaad installs one into a project, it removes
the `disable-model-invocation` line where there is one, and may rename the copy `<name>-local`.
Nothing else changes.

| Skill | Upstream | Copyright | License | Upstream commit |
|---|---|---|---|---|
| unslop | [cursor/plugins](https://github.com/cursor/plugins), `pstack/skills/unslop` | 2026 Lauren Tan | MIT | `ee0b0d82edfc` |
| humanizer | [blader/humanizer](https://github.com/blader/humanizer) | 2025 Siqi Chen | MIT | `a32f24407364` |
| ponytail | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), `skills/ponytail` | 2026 DietrichGebert | MIT | `ebd8654c2c62` |
| ponytail-review | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), `skills/ponytail-review` | 2026 DietrichGebert | MIT | `ebd8654c2c62` |
| grilling | [mattpocock/skills](https://github.com/mattpocock/skills), `skills/productivity/grilling` | 2026 Matt Pocock | MIT | `fe3b143d813e` |
| grill-me | [mattpocock/skills](https://github.com/mattpocock/skills), `skills/productivity/grill-me` | 2026 Matt Pocock | MIT | `fe3b143d813e` |

The full license texts are in each `jugaad/vendor/<skill>/LICENSE`.
