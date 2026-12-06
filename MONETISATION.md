# GridBloom — Monetisation Architecture

> status: designed (not yet integrated — requires Godot + Android export)
> ad network: Google AdMob (official SDK)
> ad unit IDs: TEST IDs only during development
> live ads: NEVER enabled during testing

## 1. Ad Placements

| Placement | Type | Trigger | Frequency Cap |
|-----------|------|---------|---------------|
| Home screen banner (optional) | Banner | Persistent, bottom of screen | 1 banner max |
| Game-over screen | Interstitial | After game ends, before restart | Max 1 per 3 games |
| Revive / extra move | Rewarded | User chooses to continue after game-over | Unlimited (user-initiated) |
| Theme unlock reward | Rewarded | User chooses to watch for theme unlock | Unlimited (user-initiated) |
| Daily challenge bonus | Rewarded | Optional bonus after daily challenge | 1 per day |

## 2. Reward Rules

| Reward | Condition | Ad Required |
|--------|-----------|-------------|
| Revive with 1 extra placement | After game-over, user taps "Revive" | Yes — watched to completion |
| Extra move (Classic Mode) | During gameplay, user taps "Extra Move" | Yes — watched to completion |
| Instant theme unlock | User taps "Watch ad to unlock" | Yes — watched to completion |
| Daily challenge score bonus | After completing daily challenge | Optional |

**Rule:** Never force an ad to continue ordinary gameplay. The game is fully playable without watching any advertisement.

## 3. Frequency Limits

- Interstitial: maximum 1 per 3 games, never during active gameplay, only at natural breaks (game-over, home screen)
- Rewarded: unlimited but only when user explicitly chooses
- Banner: 1 max, if implemented

## 4. AdMob Setup (requires your AdMob account)

Because AdMob requires a Google account, these steps must be done manually by you:

1. Go to https://apps.admob.com/
2. Sign in with your Google account
3. Add app → "GridBloom: Block Puzzle" → Android
4. Create ad units:
   - Interstitial: `ca-app-pub-3940256099942544/1033173712` (TEST ID)
   - Rewarded: `ca-app-pub-3940256099942544/5224354917` (TEST ID)
   - Banner: `ca-app-pub-3940256099942544/6300978111` (TEST ID)
5. Replace test IDs with your real IDs before release
6. Integrate Google Mobile Ads SDK for Godot (investigate maintained plugin)

> Note: During development, ONLY use Google test ad unit IDs. Never use live IDs. Never click live ads during testing.

## 5. Privacy & Consent

- No personal data collected
- No user accounts, no email, no location
- Local save only (user://savegame.json on device)
- If serving personalized ads, show consent dialog per Google requirements (GDPR/CCPA)
- Draft Privacy Policy included in `PLAYSTORE/privacy_policy.md`

## 6. Testing Procedure

1. Build debug APK with test ad unit IDs
2. Verify ads do NOT appear during active gameplay
3. Verify rewarded ads grant the promised reward
4. Verify interstitial frequency cap works
5. Verify game is fully playable without watching ads
6. Never click live ads; use test IDs only

## 7. AdMob Integration Status

| Item | Status |
|------|--------|
| AdMob account configured | ❌ Requires your manual setup |
| Godot AdMob plugin selected | ❌ Pending research |
| Test ad unit IDs ready | ✅ (Google test IDs documented) |
| Live ad unit IDs | ❌ Not used (your account needed) |
| GDPR/CCPA consent | ⚠️ Draft needed |
| Debug APK with ads | ❌ Cannot build (Godot not installed) |

## 8. Future Optional IAP

- Remove ads (one-time purchase)
- Cosmetic themes (one-time or bundle)
- Not implemented in MVP