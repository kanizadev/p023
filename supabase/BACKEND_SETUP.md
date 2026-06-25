# CalorieAI Backend Setup (Supabase — optional)

> **AI calorie detection** now uses Firebase AI Logic. See [FIREBASE_SETUP.md](../FIREBASE_SETUP.md).

Supabase is optional and only needed if you want cloud sync instead of local-only storage.

## 1) Run database scripts

In Supabase Dashboard -> SQL Editor:

1. Run `supabase/schema.sql`
2. Run `supabase/storage_policies.sql`

This creates:
- tables (`profiles`, `meals`, `meal_items`, `water_logs`, `weight_logs`)
- RLS policies
- storage bucket policies
- auto-create profile trigger on signup

## 2) Deploy edge functions

### AI food scan (optional — Firebase AI is used by default)

```bash
supabase secrets set AI_PROVIDER=gemini
supabase secrets set GEMINI_API_KEY=YOUR_GEMINI_KEY
supabase functions deploy analyze-food
```

### FatSecret food search proxy (recommended for production)

```bash
supabase secrets set FATSECRET_CLIENT_ID=YOUR_CLIENT_ID
supabase secrets set FATSECRET_CLIENT_SECRET=YOUR_CLIENT_SECRET
supabase functions deploy fatsecret
```

See [FATSECRET_SETUP.md](../FATSECRET_SETUP.md) for IP whitelisting details.

## 3) App integration

### FatSecret proxy

`POST /functions/v1/fatsecret`

```json
{ "action": "search", "query": "chicken" }
```

```json
{ "action": "getFood", "foodId": "3364" }
```

### AI scan (legacy edge function)

Body:

```json
{
  "imageBase64": "..."
}
```

Response:

```json
{
  "foods": [
    {
      "name": "Chicken Breast",
      "portion_grams": 150,
      "calories": 248,
      "protein": 46,
      "carbs": 0,
      "fat": 5
    }
  ],
  "total_calories": 248,
  "total_protein": 46,
  "total_carbs": 0,
  "total_fat": 5
}
```

## 4) Storage structure

This app uploads with user-folder paths:
- `meal-images/{user_id}/meal_...jpg`
- `profile-images/{user_id}/avatar_...jpg`

Policies enforce users can only write/delete in their own folder.
