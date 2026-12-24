# Лабораториска вежба 3 – Meal Recipes

Проектот е надградба на Лабораториска 2. Задржани се TheMealDB категориите,
пребарувањето, листата на јадења и деталите за рецептите.

## Нови функционалности

- Омилени рецепти: копчето со срце на картичката додава/отстранува рецепт.
- Посебен екран „Омилени“ во долната навигација.
- Омилените рецепти се зачувуваат локално со `shared_preferences`.
- Дневен локален потсетник во 19:00 часот (Europe/Skopje).
- Додадена е Firebase Core и Firebase Messaging иницијализација.

## Стартување на апликацијата

1. Отпакувајте го ZIP фајлот и отворете го проектот во Android Studio или VS Code.
2. Во терминал, во главниот фолдер на проектот, извршете:

   ```bash
   flutter pub get
   flutter run
   ```

3. Дозволете нотификации кога Android ќе побара дозвола.

## Поврзување со Firebase

1. Отворете https://console.firebase.google.com/ и креирајте Firebase project.
2. Додајте Android апликација со package name:
   `com.example.second_laboratory_exercise`
3. Преземете `google-services.json` и поставете го во:
   `android/app/google-services.json`
   (Gradle плагинот `com.google.gms.google-services` е веќе додаден и се
   активира автоматски кога овој фајл постои.)
4. Извршете `flutter pub get` и `flutter run`.

Во конзолата се гледа `FCM token: ...`. Апликацијата се претплатува на topic
`daily_recipe`.

### Тест на push нотификација
Firebase Console → Messaging → New campaign → Notification → пополнете наслов и
текст → Send test message (залепете го FCM token) или таргетирајте го topic-от
`daily_recipe`. Допир на нотификацијата отвора рандом рецепт.

## Дневна нотификација

Локалниот потсетник е закажан секој ден во 19:00 часот (Europe/Skopje).
Текстот го потсетува корисникот да ја отвори апликацијата и да открие случаен
рецепт преку shuffle копчето во екранот Категории.
Допир на нотификацијата отвора рандом рецепт на денот.
Времето може да се смени во `lib/services/notification_service.dart`.

## Screenshots

![Категории](screens/categories.png)
![Јадења по категорија](screens/dishesPerCategory.png)
![Детали за рецепт](screens/recipeDetails.png)
![Рецепт на денот](screens/recipeOfTheDay.png)

Додадете ги и сликите за Лаб 3 (екран „Омилени“, нотификација) во `screens/`
и наведете ги овде.
