# Проект 7-го спринта

### Описание
Репозиторий предназначен для сдачи проекта 7-го спринта

### Как работать с репозиторием
1. В вашем GitHub-аккаунте автоматически создастся репозиторий `de-project-sprint-7` после того, как вы привяжете свой GitHub-аккаунт на Платформе.
2. Скопируйте репозиторий на свой компьютер. В качестве пароля укажите ваш `Access Token`, который нужно получить на странице [Personal Access Tokens](https://github.com/settings/tokens)):
	* `git clone https://github.com/{{ username }}/de-project-sprint-7.git`
3. Перейдите в директорию с проектом: 
	* `cd de-project-sprint-7`
4. Выполните проект и сохраните получившийся код в локальном репозитории:
	* `git add .`
	* `git commit -m 'my best commit'`
5. Обновите репозиторий в вашем GutHub-аккаунте:
	* `git push origin main`

### Структура репозитория
Вложенные файлы в репозиторий будут использоваться для проверки и предоставления обратной связи по проекту. Поэтому постарайтесь публиковать ваше решение согласно установленной структуре — так будет проще соотнести задания с решениями.

Внутри `src` расположены две папки:
- `/src/dags`;
- `/src/sql`.

### Порядок запуска скриптов

1. `src/scripts/fakedata.py` — генерация фейковых данных в `src/fakedata/*.csv`:
   `uv run src/scripts/fakedata.py`
2. `src/scripts/schemas.sql` — создание схем
3. `src/scripts/stg-ddl.sql` — создание таблиц слоя STG.
4. `src/scripts/stg-read.sql` — очистка и загрузка CSV в STG.
5. `src/scripts/dds-ddl.sql` — создание таблиц слоя DDS.
6. `src/scripts/stg2dds.sql` — очистка и загрузка DDS из STG.
7. `src/scripts/mart-ddl.sql` — создание витрины 
8. `src/scripts/dds2mart.sql` — расчёт и загрузка витрины из DDS.
9. `src/scripts/reports.sqlпш` — создание отчётных views поверх витрины.
10. `src/scripts/checks.sql` — проверки качества данных 