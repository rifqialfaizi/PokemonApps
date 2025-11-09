# PokémonApp 🐣
A modern iOS application for browsing and searching Pokémon, built with MVVM architecture and RxSwift for reactive programming.

## Preview
![Screen Recording 2025-11-09 at 15 43 09](https://github.com/user-attachments/assets/e8c119aa-9690-402a-9310-655c437dedb3)

## Features
- **User Authentication:** Register and login with secure password hashing
- **Browse Pokémon:** Scroll through a paginated list of Pokémon (10 at a time)
- **Search:** Find specific Pokémon by name
- **View Details:** See detailed information including abilities, sprites, and stats (only works also when the connection lost)
- **User Profile:** View logged-in user and logout functionality
- **Offline Authentication:** Login/register works without internet (local database)

## Libraries
- **Alamofire**	HTTP networking and API requests
- **Kingfisher**	Async image downloading and caching
- **RxSwift**	Reactive programming and data binding
- **MBProgressHUD**	Loading indicators and progress views
- **XLPagerTabStrip**	Tab navigation between Home and Profile
- **CouchbaseLite**	Local database for authentication storage

## Architecture Pattern
MVVM (Model-View-ViewModel)

## Installation Steps

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/PokemonApp.git
cd PokemonApp

# 2. Install dependencies
pod install

# 3. Open workspace
open PokemonApp.xcworkspace

# 4. Build and run (⌘ + R)
```

## API Used
- PokeAPI: https://pokeapi.co/api/v2/
  - /pokemon?limit=10&offset=0 - List Pokémon
  - /pokemon/{name} - Get Pokémon details
