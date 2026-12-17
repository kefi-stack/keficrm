# KEFI BUILDEX CRM - ഓൺലൈൻ പതിപ്പ് (എല്ലാ ഫോണിലും ഒരേ ഡാറ്റ)

ഫയലുകൾ: index.html (ആപ്പ്), config.js (നിങ്ങൾ പൂരിപ്പിക്കണം), supabase_setup.sql (ഡാറ്റാബേസ്), manifest.webmanifest, sw.js, icon.svg

## ഘട്ടം 1: Supabase ഡാറ്റാബേസ് (ഫ്രീ)
1. supabase.com-ൽ നിങ്ങളുടെ ഇമെയിലിൽ അക്കൗണ്ട് ഉണ്ടാക്കി 2-step verification ഓണാക്കുക.
2. New project ഉണ്ടാക്കുക (പേര്: kefi-crm, ഒരു ഡാറ്റാബേസ് പാസ്‌വേഡ് വെച്ച് സുരക്ഷിതമായി സൂക്ഷിക്കുക, Region: Mumbai / South Asia ലഭ്യമെങ്കിൽ).
3. SQL Editor -> New query -> supabase_setup.sql മുഴുവൻ paste ചെയ്ത് Run അമർത്തുക. "Success" കാണണം.
4. Authentication -> Sign In / Providers -> Email എന്നതിൽ **Confirm email ഓഫ്** ആക്കുക (മെനുവിന്റെ പേര് മാറിയിരിക്കാം). ഇത് ചെയ്തില്ലെങ്കിൽ register ചെയ്യാൻ കഴിയില്ല.
5. Project Settings -> API: **Project URL**, **anon public key** എന്നിവ കോപ്പി ചെയ്ത് config.js-ൽ paste ചെയ്യുക. service_role key ഒരിക്കലും ഇതിൽ ഇടരുത്, ആർക്കും കൊടുക്കരുത്.

## ഘട്ടം 2: ആപ്പ് ഹോസ്റ്റ് ചെയ്യുക (ഫ്രീ)
Cloudflare: dash.cloudflare.com -> Workers & Pages -> Create -> Pages -> Upload assets (direct upload) -> ഈ ഫോൾഡറിലെ എല്ലാ ഫയലുകളും ഇട്ട് Deploy. കിട്ടുന്ന ലിങ്ക് (xxxx.pages.dev) ആണ് ആപ്പ്.
(ബദൽ: GitHub-ൽ ഒരു repository ഉണ്ടാക്കി ഫയലുകൾ ഇട്ട് Settings -> Pages ഓൺ ചെയ്യുക. ശ്രദ്ധിക്കുക: ഫ്രീ GitHub Pages-ന് repository public ആയിരിക്കണം, config.js-ലെ anon key public ആകുന്നത് സുരക്ഷാ പ്രശ്നമല്ല, പക്ഷേ service_role key ഒരിക്കലും ഇടരുത്.)

## ഘട്ടം 3: ആദ്യ ഉപയോഗം
1. ലിങ്ക് തുറന്ന് **ഉടനെ** Register ചെയ്യുക. ആദ്യം register ചെയ്യുന്ന ആൾ Owner ആകും. നിങ്ങൾ തന്നെ ആദ്യം ചെയ്യണം.
2. Staff ഓരോരുത്തരും അവരവരുടെ ഫോണിൽ ലിങ്ക് തുറന്ന് Register ചെയ്യുക (Name, Mobile, Passcode 6 മുതൽ 8 വരെ അക്കങ്ങൾ).
3. Owner: More -> Staff and users -> ഓരോരുത്തരെയും **Approve / Enable** ചെയ്യുക. Owner ആകാൻ അപേക്ഷിച്ചവർക്ക് "Approve as Owner" ഉണ്ട്.
4. Chrome മെനു -> Add to Home screen (Install app) ചെയ്താൽ ആപ്പ് പോലെ ഉപയോഗിക്കാം.

## ശ്രദ്ധിക്കേണ്ടത്
- Supabase ഫ്രീ പ്ലാനിൽ ഒരാഴ്ച ഉപയോഗം ഇല്ലെങ്കിൽ പ്രോജക്ട് pause ആകും (ഡാഷ്‌ബോർഡിൽ നിന്ന് resume ചെയ്യാം). ഫ്രീ പ്ലാനിൽ ഓട്ടോ ബാക്കപ്പ് ഇല്ല: ആഴ്ചയിൽ ഒരിക്കൽ Owner **More -> Copy backup** എടുത്ത് സൂക്ഷിക്കുക.
- Staff ജോലി വിട്ടാൽ / ഫോൺ നഷ്ടപ്പെട്ടാൽ ഉടനെ Disable ചെയ്യുക.
- ഇന്റർനെറ്റ് ഉണ്ടെങ്കിലേ ആപ്പ് പ്രവർത്തിക്കൂ.
- ഒരേ കസ്റ്റമറെ രണ്ടുപേർ ഒരേ സമയം edit ചെയ്താൽ അവസാനം സേവ് ചെയ്തത് നിലനിൽക്കും.
- പഴയ (ബ്രൗസർ) ആപ്പിലെ ഡാറ്റ ഉണ്ടെങ്കിൽ അതിൽ Copy backup എടുത്ത്, ഇതിൽ Owner ആയി More -> Restore backup വഴി ചേർക്കാം.
