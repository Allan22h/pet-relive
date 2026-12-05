# Pet Relive — AR dog prototype

A dog in augmented reality on your phone, in the browser. Place it on your real floor, throw a ball for fetch, and pet it.

- **Android (Chrome):** real WebXR AR. The dog is anchored to your floor and stays put as you walk around.
- **iPhone:** iOS browsers don't support WebXR AR, so the app uses camera mode: the dog is drawn over the live camera and follows the phone's orientation.
- **Meta Quest 3:** also works as mixed reality with hands or controllers.
- Upload a dog photo to color the simple dog, or load a realistic rigged dog (`.glb` / `.fbx`) with walk, run, idle and sit clips.

Built with Three.js loaded from a CDN. No build step: the whole app is `index.html`.

## Run it

1. Turn on GitHub Pages: Settings → Pages → Deploy from a branch → `main` / root. (Free accounts need a public repo for Pages.)
2. Open `https://<your-user>.github.io/<repo>/` on your phone.
3. Tap **Start AR** (Android) or **Start camera mode** (iPhone).

## Accounts: keep the dog on the server

With a server set up, people log in with email and password, and their dog (3D model, bark, name, habits, size, colors, animation choices) is saved to their account. Logging in on any phone brings it back. Without a server the app still works and keeps the dog on that phone only.

The server is a free [Supabase](https://supabase.com) project:

1. Create a project at supabase.com.
2. In **SQL Editor**, paste the contents of `supabase-setup.sql` and press **Run**. This creates the `pets` table, a private `pets` storage bucket, and rules so each person can only reach their own dog.
3. In **Authentication → URL Configuration**, set **Site URL** to `https://allan22h.github.io/pet-relive/` so the confirmation and password-reset emails link back to the app.
4. In **Project Settings → API**, copy the **Project URL** and the **anon public** key into `config.js`.

## If an uploaded dog slides instead of walking

The app guesses which animation is walking from the clip names, and from how much each clip moves when the names say nothing (for example `Take 001`). If it guesses wrong, open **Its animations** under the model and pick the right clip for each action, then use **Leg speed** so the steps match the ground. Your choices are saved with the dog. If the model has no walking animation at all, the app swings the legs itself when it can find the leg bones.
