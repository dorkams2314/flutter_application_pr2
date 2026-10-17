# Notes

A basic Flutter notes app with an English interface.

- Enter text and tap **Save** to add a note to the list below.
- Tap a note's **Edit note** icon, change the text, and tap **Save changes**.
- Tap **Cancel** to discard an edit.
- Tap a note's **Delete note** icon to remove it.
- Use **Search notes** to filter notes by text (case-insensitive).
- Use **Sort notes** to show oldest or newest notes first, including search results.
- Empty or whitespace-only notes are rejected.
- Tap the theme icon in the toolbar to switch between light and dark themes.

Search is managed by `NotesSearchCubit`. `BlocProvider` owns the Cubit, and
`BlocBuilder` rebuilds the note list whenever the search query changes.

Theme switching is managed by `ThemeProvider`, a `ChangeNotifier` provided above
`MyApp` by `ChangeNotifierProvider`. The interface uses `context.watch` to react
to theme changes and `context.read` to call `toggleTheme()` from the toolbar.
The app starts in light mode; the selected theme lasts for the current session.

`NotesSortProvider` manages the selected note order through `ChangeNotifier`.
`MultiProvider` supplies both providers. Sorting uses creation order and keeps
edit and delete actions tied to the original notes. Editing a note does not
change its position. The sort selection lasts for the current session.

Notes are kept in memory for the current app session and are cleared when the app restarts.

Run the app with `flutter run`.
