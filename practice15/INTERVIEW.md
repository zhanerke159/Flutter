# INTERVIEW — Meal Planner (Lab 2)

These answers are written for the Practice 15 format: **definition → where I use it → one level deeper**.

## 1. What is a Flutter widget?

A widget is an immutable description of part of the user interface. In this project, screens and reusable UI elements in `lib/features/catalog/`, `lib/features/plan/`, and `lib/features/settings/` are built from widgets. Flutter uses the widget tree to describe the interface and rebuilds the necessary parts when the state changes.

## 2. What is the difference between StatelessWidget and StatefulWidget?

A `StatelessWidget` does not manage mutable state of its own, while a `StatefulWidget` has a separate `State` object that can change over time. In this app, a screen or component uses a stateful widget when it needs to manage temporary UI state, such as text-field controllers or form validation. For data shared between screens, this project uses Provider and `ChangeNotifier` instead of keeping all application state inside widgets.

## 3. What does setState() do?

`setState()` tells Flutter that the state of a `StatefulWidget` has changed and that its UI should be rebuilt. It is suitable for small, local changes that belong to one widget, such as toggling a local UI option. In this project, shared catalogue and plan data is handled through notifiers, so `setState()` is not the main application-wide state-management solution.

## 4. What is ChangeNotifier?

`ChangeNotifier` is a class that can notify listeners when its data changes. In this project, feature notifiers use it to expose changes in catalogue, plans, authentication, or settings to the UI. After updating the state, a notifier calls `notifyListeners()`, and widgets listening through Provider can rebuild.

## 5. What is Provider?

Provider is a package that makes objects available to widgets in the widget tree and helps widgets listen to changes. This project uses Provider to make feature notifiers available to the screens. A widget uses `context.watch<T>()` when it needs to rebuild after changes, and `context.read<T>()` when it only needs to call a method.

## 6. What is the difference between watch() and read()?

`watch()` subscribes the widget to changes, while `read()` obtains the object without subscribing to updates. In this project, a screen uses `watch()` to display changing loading, error, or data states, and `read()` to call actions such as loading data or submitting a form. This distinction avoids unnecessary rebuilds when a widget only needs to trigger an operation.

## 7. What is a Future in Dart?

A `Future` represents a value or error that will become available later, usually after an asynchronous operation. In this project, repository methods return Futures because HTTP requests and storage operations do not finish immediately. The UI can await the result through a notifier and display loading, data, or error states instead of blocking the app.

## 8. What do async and await mean?

`async` marks a function that performs asynchronous work, and `await` pauses that function until a Future completes without blocking the whole application. The API and repository layers use asynchronous methods for network requests, while notifiers await those methods before updating their state. Errors from awaited operations can be handled with `try` and `catch`.

## 9. What is a REST API?

A REST API lets an application communicate with a server through HTTP requests and resource-based URLs. This app gets recipe data from TheMealDB and stores the user's meal-plan collection through MockAPI.io; authentication is also part of the project. The catalogue API is public, while the plan collection uses the configured MockAPI resource and its own data fields.

## 10. What are the main HTTP methods?

`GET` retrieves data, `POST` creates or submits data, `PUT` or `PATCH` updates data, and `DELETE` removes data. In this project, the repositories use the methods required by the catalogue, plan, and authentication endpoints. The exact method and endpoint should be checked in the corresponding repository before explaining a specific operation.

## 11. What is JSON and why do we use fromJson()?

JSON is a text format commonly used by APIs to transfer structured data. In this project, model classes convert decoded API maps into Dart objects through methods such as `Meal.fromJson`. This keeps the rest of the application working with typed Dart fields instead of repeatedly reading raw map keys.

## 12. What is the difference between int and double in Dart?

`int` represents whole numbers, while `double` represents numbers that can contain a fractional part. In this project, values such as servings or identifiers should be treated according to the type returned by the API, and numeric JSON values may need safe conversion. I check the actual JSON value and model field type rather than assuming every number is an `int`.

## 13. What is the repository pattern?

A repository separates the code that obtains or stores data from the UI and state-management code. In this project, catalogue and plan repositories communicate with their data sources, while feature notifiers call repository methods. This makes the data source easier to replace and allows fake repositories to be used for tests or offline demonstrations.

## 14. Why do we use interfaces or abstract repositories?

An abstract repository defines what operations are available without specifying how the data is obtained. The app can provide a real HTTP implementation or a fake implementation behind the same contract. This reduces coupling because the notifier depends on the repository abstraction rather than directly creating an HTTP request.

## 15. What are fake repositories and why are they useful?

A fake repository returns prepared data or controlled errors without depending on a real network service. This project includes fake repositories that can be selected for an offline demonstration using `USE_FAKES=true`. They make demonstrations and tests more predictable because they do not depend on internet access or the availability of an external API.

## 16. What is dependency injection?

Dependency injection means giving a class the objects it needs instead of making it create those dependencies itself. In this project, repositories and notifiers are connected during application setup, and feature logic receives its repository dependency. This makes it possible to provide a fake repository in demo or test mode and a real repository in normal mode.

## 17. Why do we need error handling for HTTP requests?

Network requests can fail because of connection problems, timeouts, invalid responses, or server errors. The project centralizes HTTP communication and error handling in the API/repository layer, then the feature state can expose an error for the UI to display. Separating error handling from widgets keeps screens focused on presenting the current state.

## 18. What is the purpose of local storage in this app?

Local storage keeps selected information on the device so the app can reuse it between launches or while offline. This project uses `shared_preferences` for simple preferences, secure storage for authentication tokens, and a file cache for cached data. These storage types are chosen according to the sensitivity and structure of the information being saved.

## 19. What is the difference between shared_preferences and secure storage?

`shared_preferences` is intended for small, non-sensitive key-value settings, while secure storage is intended for sensitive values such as authentication tokens. In this project, preferences such as profile or app settings belong in shared preferences, and the login token belongs in secure storage. A token should not be stored as an ordinary preference because it is sensitive authentication data.

## 20. What is the purpose of unit and widget tests?

A unit test checks a small piece of logic, such as a model conversion or repository behaviour, while a widget test checks UI behaviour in a test environment. This project has a `test/` directory for testing its models, features, and widgets. Fake repositories help tests run predictably without requiring live API calls.

---

## Extra questions to rehearse

- Why did the team divide the work by features instead of by technical layers?
- What would happen if the MockAPI host were hardcoded in the repository?
- Why is the `Ingredient` list built from the API's numbered ingredient and measure fields?
- What happens in the UI when a request is loading, fails, returns an empty list, or succeeds?
- How would you add a new field to a meal-plan item safely?
