# Calculator preț

Calculează costul și prețul de vânzare pentru folii și pungi multistrat: materiale, grosimi, pierderi, prelucrare, accesorii (bandă adezivă, ziplock, găuri, perforare) și adaos. Prețurile materialelor se pot importa din „Situația stocurilor” din Saga (PDF sau Excel).

Aplicația este o pagină web (GitHub Pages) cu datele într-o bază Supabase. Se poate instala pe telefon și pe calculator ca aplicație.

## Structura
| Fișier | Rol |
|---|---|
| `calculator-pret.html` | aplicația (sursa) |
| `shell/` | login și legătura cu Supabase |
| `build.py` | asamblează `docs/index.html` |
| `docs/` | site-ul publicat pe GitHub Pages |
| `docs/config.js` | adresa și cheia publică Supabase |
| `supabase/schema.sql` | tabelele și regulile de acces |

După orice modificare în `calculator-pret.html` sau `shell/`, rulați `python3 build.py`.

## Instalare (o singură dată)

### 1. Supabase
1. **SQL Editor → New query**: lipiți tot conținutul din `supabase/instalare.sql` (tabele, reguli de acces și datele de pornire) → **Run**.
2. **Authentication → Sign In / Providers → Email**: dezactivați **Allow new users to sign up**, ca să intre doar cine e invitat.
3. **Authentication → URL Configuration**:
   - **Site URL**: adresa aplicației, de ex. `https://vlmpoliplast.github.io/calculator-pret/`
   - **Redirect URLs**: aceeași adresă.
4. **Project Settings → API**: copiați **Project URL** și cheia **anon / publishable** în `docs/config.js`.

### 2. GitHub Pages
**Settings → Pages → Build and deployment**: Source **Deploy from a branch**, Branch **main**, folder **/docs** → **Save**. După 1-2 minute aplicația apare la adresa afișată acolo.

## Colegii
- **Adăugare:** Supabase → **Authentication → Users → Invite user** → emailul colegului. Primește un email, apasă linkul și își alege parola.
- **Rol:** Supabase → **Table Editor → members** → coloana `role`:
  - `editor`: modifică (implicit)
  - `viewer`: doar vede prețurile
  - `admin`: administrator
- **Scoatere:** Authentication → Users → utilizatorul → **Delete user**.

## Instalare ca aplicație
- **iPhone (Safari):** Share → **Adaugă pe ecranul principal**
- **Android (Chrome):** meniul ⋮ → **Instalează aplicația**
- **Windows (Chrome/Edge):** iconița de instalare din bara de adrese
