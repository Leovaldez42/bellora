# Archived questions (removed from v1.json)

**Archived:** 20 Dec 2026
**Reason:** User feedback asked to tighten onboarding by removing questions 12, 13, 15 and 19 from the application.
**Source:** branch `feature/member-app`, HEAD `8cbc033`, file `assets/questionnaire/v1.json`.
**Numbering:** 1-based position in the questionnaire before the removal. The app and the Questionnaire Canvas use the same numbering.

This file keeps the four removed questions exactly as they were, so they can come back later without being rewritten.

---

## Summary

| Old no. | ID | Section | Prompt | Type | Required |
|---|---|---|---|---|---|
| 12 | `q12` | What you're looking for (`looking`) | Do you have children? | singleSelect | No (optional) |
| 13 | `q13` | What you're looking for (`looking`) | How do you feel about having children? | singleSelect | Yes |
| 15 | `q15` | Values and beliefs (`values`) | How much does faith shape your daily life? | slider 1–5 | Yes |
| 19 | `q19` | Family (`family`) | How involved should families be in choosing a partner? | slider 1–5 | Yes |

JSON lines in `assets/questionnaire/v1.json` at `8cbc033`: `q12` starts at line 645, `q13` at 680, `q15` at 790, `q19` at 955.

---

## 12. `q12`: Do you have children?

- **Section:** What you're looking for (`looking`), second section
- **Type:** `singleSelect`
- **Required:** No (optional)
- **Usage:** `profile`, `matching`
- **Weight:** none (`null`)
- **Privacy line:** "Optional. Shown on your profile if you answer. Having children is not a firm no."
- **Why we ask:** "You can skip this, or say prefer not to say. Neither is treated as having children."
- **Helper:** none
- **Can hide:** No
- **Options:** No (`no`) · Yes, they live with me (`with_me`) · Yes, they live elsewhere (`elsewhere`) · Prefer not to say (`prefer_not`)

Original JSON:
```json
{
  "id": "q12",
  "prompt": "Do you have children?",
  "type": "singleSelect",
  "required": false,
  "usage": [
    "profile",
    "matching"
  ],
  "weight": null,
  "privacy": "Optional. Shown on your profile if you answer. Having children is not a firm no.",
  "whyWeAsk": "You can skip this, or say prefer not to say. Neither is treated as having children.",
  "helper": null,
  "canHide": false,
  "spec": {
    "options": [
      {
        "id": "no",
        "label": "No"
      },
      {
        "id": "with_me",
        "label": "Yes, they live with me"
      },
      {
        "id": "elsewhere",
        "label": "Yes, they live elsewhere"
      },
      {
        "id": "prefer_not",
        "label": "Prefer not to say"
      }
    ]
  }
}
```

**Where it could return:** profile enrichment after acceptance ("Tell us a little more about you"), as an optional, profile-only field. Earlier decision to keep: optional, and never a firm no.

---

## 13. `q13`: How do you feel about having children?

- **Section:** What you're looking for (`looking`), second section
- **Type:** `singleSelect`
- **Required:** Yes
- **Usage:** `matching`, `profile`
- **Weight:** 3 (High)
- **Privacy line:** "Used for matching as a soft preference, never as a filter. Shown on your profile."
- **Why we ask:** "This adds to a match score only. It is never a must-have or a hard filter."
- **Helper:** none
- **Can hide:** No
- **Options:** I'd like children (`want`) · I'm open to it (`open`) · I'm not sure yet (`unsure`) · I don't want children (`no`)

Original JSON:
```json
{
  "id": "q13",
  "prompt": "How do you feel about having children?",
  "type": "singleSelect",
  "required": true,
  "usage": [
    "matching",
    "profile"
  ],
  "weight": 3,
  "privacy": "Used for matching as a soft preference, never as a filter. Shown on your profile.",
  "whyWeAsk": "This adds to a match score only. It is never a must-have or a hard filter.",
  "helper": null,
  "canHide": false,
  "spec": {
    "options": [
      {
        "id": "want",
        "label": "I'd like children"
      },
      {
        "id": "open",
        "label": "I'm open to it"
      },
      {
        "id": "unsure",
        "label": "I'm not sure yet"
      },
      {
        "id": "no",
        "label": "I don't want children"
      }
    ]
  }
}
```

**Where it could return:** v2 matching, or a short follow-up once a member is accepted, before introductions start. Earlier decision to keep: a soft score only, never a filter or must-have.

---

## 15. `q15`: How much does faith shape your daily life?

- **Section:** Values and beliefs (`values`), third section
- **Type:** `slider`, 1 to 5
- **Required:** Yes
- **Usage:** `matching`, `profile`
- **Weight:** 3 (High)
- **Privacy line:** "You can hide this from your profile. Used for matching."
- **Why we ask:** "This sits beside faith, and you can hide it from your profile."
- **Helper:** none
- **Can hide:** Yes
- **Scale labels:** "Not at all" (1) to "At the centre of my life" (5)

Original JSON:
```json
{
  "id": "q15",
  "prompt": "How much does faith shape your daily life?",
  "type": "slider",
  "required": true,
  "usage": [
    "matching",
    "profile"
  ],
  "weight": 3,
  "privacy": "You can hide this from your profile. Used for matching.",
  "whyWeAsk": "This sits beside faith, and you can hide it from your profile.",
  "helper": null,
  "canHide": true,
  "spec": {
    "min": 1,
    "max": 5,
    "minLabel": "Not at all",
    "maxLabel": "At the centre of my life"
  }
}
```

**Where it could return:** profile enrichment after acceptance, next to `q14` ("What is your faith or background?"), which stays in the application. If it returns, consider making it optional.

---

## 19. `q19`: How involved should families be in choosing a partner?

- **Section:** Family (`family`), fourth section
- **Type:** `slider`, 1 to 5
- **Required:** Yes
- **Usage:** `matching` only
- **Weight:** 3 (High)
- **Privacy line:** "Used for matching. Not shown on your profile."
- **Why we ask:** none
- **Helper:** none
- **Can hide:** No
- **Scale labels:** "Our decision, families informed" (1) to "Families closely involved" (5)

Original JSON:
```json
{
  "id": "q19",
  "prompt": "How involved should families be in choosing a partner?",
  "type": "slider",
  "required": true,
  "usage": [
    "matching"
  ],
  "weight": 3,
  "privacy": "Used for matching. Not shown on your profile.",
  "whyWeAsk": null,
  "helper": null,
  "canHide": false,
  "spec": {
    "min": 1,
    "max": 5,
    "minLabel": "Our decision, families informed",
    "maxLabel": "Families closely involved"
  }
}
```

**Where it could return:** v2 matching, or a reviewer-only follow-up before the first introduction. If it returns, keep it matching-only and not shown on the profile.

---

## Notes for reuse

- Keep the same IDs (`q12`, `q13`, `q15`, `q19`) if these come back. Answers already saved under those keys in older `applications/{uid}` documents will then line up again.
- Applications sent before the removal may still hold `q12`, `q13`, `q15` and `q19` answers in Firestore. The removal does not delete them.
- If a question comes back in a different place (for example after acceptance), it can keep its ID but move to a new section.
