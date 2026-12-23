# Разрешение конфликта

Реальный учебный конфликт создан в первой строке README в ветках main и feature/documentation. Обе ветки меняли одно название.

```text
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.

```

Конфликтующий фрагмент

```text
<<<<<<< HEAD
# Учёт ремонта оборудования
=======
# Система ремонтных заявок
>>>>>>> feature/documentation
```

Решение — объединено название проекта и описание системы. Маркеры удалены вручную. Конфликт затрагивает документацию, метаданные сохранены.
