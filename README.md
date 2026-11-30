# Portofolio with Flutter

> [!IMPORTANT]
> Repository for the mandatory course "Platform-Based Programming (CSGE602022)"  
> Faculty of Computer Science, Universitas Indonesia.
> 
> Ilham Firmansyah ([@RedStone576](https://github.com/redstone576)) - 2506532643, 06.00.12.01 - PBP E

## NOTES
https://csui.cesilia.dev/pbp/

## Deployment
- https://ilham.csui.me (web build)
- https://ilham-naufal-portofolio.pws.cs.ui.ac.id (backend)

## Local development

- clone the previous Django project, setup venv, install the requirements, do the migrations, and run the server
```sh
λ git clone https://github.com/RedStone576/pbp-django.git
λ cd pbp-django
λ python -m venv .venv
λ source .venv/bin/activate
λ pip install -r requirements.txt
λ python manage.py migrate
λ python manage.py runserver
```

- with the Django's port running: 
```sh 
λ flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

- Generating JSON models: 
```sh
λ dart run build_runner build --delete-conflicting-outputs
```

## Essay
- Tugas 7: [./essay/tugas7.md](https://github.com/RedStone576/pbp_flutter/blob/master/essay/tugas7.md)
- Tugas 8: [./essay/tugas8.md](https://github.com/RedStone576/pbp_flutter/blob/master/essay/tugas8.md)
- Tugas 9: [./essay/tugas9.md](https://github.com/RedStone576/pbp_flutter/blob/master/essay/tugas9.md)

## Credits
- PBP Fasilkom Ganjil 26/27
