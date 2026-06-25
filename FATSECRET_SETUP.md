# FatSecret API Setup

CalorieAI uses the [FatSecret Platform API](https://platform.fatsecret.com/docs/guides/authentication/oauth2) for food search and accurate calorie/macro data.

## 1) Get API credentials

1. Register at [FatSecret Platform](https://platform.fatsecret.com/my-account/api-key)
2. Create an OAuth 2.0 app
3. Copy **Client ID** and **Client Secret** (secret is shown only once)

## 2) Add to `.env`

```env
FATSECRET_CLIENT_ID=your_client_id
FATSECRET_CLIENT_SECRET=your_client_secret
```

## 3) Whitelist your IP address

FatSecret requires OAuth tokens from **whitelisted IP addresses**.

1. Open your app in the [FatSecret developer dashboard](https://platform.fatsecret.com/my-account/api-key)
2. Add your development machine's public IP
3. For production mobile apps, use the **Supabase proxy** (step 4) instead of calling FatSecret from the phone

## 4) Production: Supabase proxy (recommended)

FatSecret recommends a server proxy so credentials stay off the device.

Deploy the edge function:

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase secrets set FATSECRET_CLIENT_ID=your_client_id
supabase secrets set FATSECRET_CLIENT_SECRET=your_client_secret
supabase functions deploy fatsecret
```

Whitelist your **Supabase edge function egress IP** in the FatSecret dashboard.

When `SUPABASE_URL` and `SUPABASE_ANON_KEY` are set in `.env`, the app automatically routes FatSecret calls through the `fatsecret` edge function.

## 5) Use in the app

1. Open **Search Food** from the home screen quick actions
2. Search for a food (e.g. "chicken breast", "banana")
3. Pick a serving size and quantity
4. Tap **Log Meal**

## API methods used

| Method | Purpose |
|--------|---------|
| `foods.search` | Search the food database |
| `food.get.v4` | Get servings and nutrition details |

Docs: [Foods: Search](https://platform.fatsecret.com/docs/v5/foods.search) · [OAuth 2.0](https://platform.fatsecret.com/docs/guides/authentication/oauth2)
