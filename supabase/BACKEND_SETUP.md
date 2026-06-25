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

## 2) Deploy AI edge function

Install Supabase CLI and login:

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
```

Set secrets:

```bash
supabase secrets set AI_PROVIDER=gemini
supabase secrets set GEMINI_API_KEY=YOUR_GEMINI_KEY
supabase secrets set OPENAI_API_KEY=YOUR_OPENAI_KEY
```

Deploy function:

```bash
supabase functions deploy analyze-food
```

## 3) App integration

This project now calls the edge function from Flutter by default.
AI keys are no longer needed in the mobile app `.env`.

`POST /functions/v1/analyze-food`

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
