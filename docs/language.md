# Language

All the text of this project uses a controlled language. This includes the README, the documents, the comments, the texts
of the window, the installers, the commit messages and the notes of each release.

| Language | Standard |
| --- | --- |
| English | ASD-STE100, *Simplified Technical English* (STE), issue 9 |
| Spanish | *Español Técnico Simplificado* (ETS), from the [thesis of Ilaria Gobbi](https://amsdottorato.unibo.it/id/eprint/6681/), University of Bologna, 2014 |

STE is an official standard. ETS is an academic proposal that uses STE as its base, and ASD does not certify it. No person
certified the text of this project. We do not have a copy of the official STE dictionary in the repository.

## Rules for the two languages

1. Write about one subject in each sentence. Write one instruction in each sentence.
2. Use one word for one meaning, and the same word each time. Use the words of the [list of terms](#list-of-terms).
3. Use the active voice. Use the passive voice only when the agent is not known or is not important.
4. Write the condition before the instruction: "If the photo has no date, select a date."
5. Write a full sentence. Do not remove articles, subjects or verbs to make it shorter.
6. Use a list or a table for complex data.
7. Do not use the semicolon.
8. Do not use slang, jokes or figures of speech.
9. Start a warning with the instruction. Then tell the reader about the risk.

Titles, buttons, labels and the cells of a table can be short phrases without a verb.

## English (STE)

| Subject | Rule |
| --- | --- |
| Length | A maximum of 20 words in an instruction and 25 words in a description |
| Paragraph | A maximum of 6 sentences |
| Instruction | Imperative: "Open the album." |
| Tenses | Infinitive, imperative, simple present, simple past and simple future. Do not use "has done" or "is doing" |
| The *-ing* form | Only as part of a technical name |
| Contractions | Do not use them: write "do not" |
| Noun groups | A maximum of three nouns together |
| Spelling | American English: "color", "organize" |

Some words that STE does not approve, and the words to use:

| Do not write | Write |
| --- | --- |
| choose, pick | select |
| need, require | "is necessary", must |
| check, verify, ensure | make sure, do a check |
| should, may, might | must, can |
| create, build, generate | make |
| allow, enable | let |
| keep (a file) | save, hold |
| want | "if it is necessary", or remove it |
| several | some, many |
| like (an example) | such as |
| turn on, turn off | set to on, set to off |

## Español (ETS)

| Tema | Regla |
| --- | --- |
| Longitud | Un máximo de 25 palabras en una instrucción y 30 en una descripción |
| Párrafo | Un máximo de 8 oraciones |
| Instrucción | Infinitivo con valor de imperativo: «Abrir el álbum.» |
| Tiempos | Infinitivo simple, presente y futuro. Solo la tercera persona. El participio es solo un adjetivo |
| Perífrasis | Solo «está» + participio, «puede» + infinitivo y «debe» + infinitivo |
| Formas no admitidas | Subjuntivo, gerundio, condicional e infinitivo compuesto |
| «Se» | Utilizar la forma simple con un sujeto: «Apheresis guarda la foto», no «se guarda la foto» |
| Preposiciones | Un máximo de tres frases preposicionales en una oración |

Algunas palabras que el diccionario del ETS no admite, y las palabras correctas:

| No escribir | Escribir |
| --- | --- |
| usar | utilizar |
| elegir | seleccionar |
| verificar | comprobar |
| ambos | los dos |

## List of terms

These technical names have one form. Product names, commands, file names and the texts of other programs do not change.

| English | Español | Meaning |
| --- | --- | --- |
| photo | foto | One image file of the user |
| original | original | The file that the camera made |
| shot | toma | One press of the button of the camera. It can make a RAW and a JPEG |
| album | álbum | The `.apheresis` folder |
| folder | carpeta | A folder of the system |
| group | grupo | Photos that are similar |
| similarity | similitud | The value that makes the groups |
| stars | estrellas | The rating of a photo, 0 to 5 |
| discard | descartar | To mark a photo as not good. It does not delete the file |
| marked photo | foto marcada | A photo that the user marked for an action |
| thumbnail | miniatura | The small image of a photo in the grid |
| HD copy | copia HD | A larger JPEG for the grid |
| preview | vista previa | The image that the program shows before an action |
| ratio | ratio | The relation between the two sides of an image |
| crop | recortar, recorte | To export a part of a photo as a JPEG copy |
| develop | revelar | To make an image from the data of the sensor |
| metadata | metadatos | The data about a photo |
| workspace | workspace | The filters that the user saved with a name. Spanish does not translate this name |
| view | vista | What the window shows: its photos, zoom and position |
| settings | ajustes | The window of preferences |
| key | clave | The API key of an AI service |
| keyring | llavero | Where the system holds keys |
| worker | proceso en segundo plano | A task that operates behind the window |

Technical verbs: import, export, compare, crop, rename, develop, group, filter, zoom, drag, click, download, install,
uninstall, save, delete, undo, decode. Spanish: importar, exportar, comparar, recortar, renombrar, revelar, agrupar,
filtrar, ampliar, arrastrar, descargar, instalar, desinstalar, guardar, borrar, deshacer, decodificar.

## Text that does not change

- The licenses, the quotations of the user, the names in the code and the output of a program.
- The results in a log. You can make the sentence simpler, but you must not change a number, a date or a conclusion.
