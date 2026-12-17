# Evidencia 10 — Política mínima de protección de claves

## Objetivo
Establecer una política normativa institucional que regule el ciclo de vida de las claves criptográficas para prevenir filtraciones y accesos no autorizados.

## Comando o procedimiento
Formulación de directivas normativas de seguridad cubriendo los aspectos esenciales de generación, almacenamiento, acceso, rotación, respaldo, revocación, exposición accidental y eliminación de claves.

## Resultado obtenido

## 17. Actividad 10 — Crear una política mínima de protección de claves

1. Generación: Las claves criptográficas deben ser generadas mediante generadores pseudoaleatorios criptográficamente seguros (CSPRNG) con longitudes mínimas estandarizadas por la industria (mínimo AES-256).
2. Almacenamiento: Queda estrictamente prohibido almacenar claves criptográficas en texto claro dentro del código fuente, scripts SQL o repositorios. Deben resguardarse en un gestor externo de secretos (Vault) o variables de entorno.
3. Acceso: El acceso a las claves de descifrado se otorgará bajo el principio de mínimo privilegio únicamente a los procesos autorizados y nunca a usuarios finales o desarrolladores de forma directa.
4. Rotación: Se establecerá una rotación periódica programada de las claves criptográficas y una rotación inmediata en caso de sospecha de compromiso de seguridad.
5. Respaldo: Los respaldos de claves deben resguardarse de forma cifrada en una ubicación física y lógica independiente de la base de datos principal.
6. Revocación: Ante una posible fuga de información, la clave afectada debe ser revocada de inmediato, procediendo al re-cifrado completo de los datos sensibles con una clave nueva.
7. Exposición accidental: Se prohíbe imprimir o exponer claves criptográficas en archivos de registro (logs), consolas de depuración, mensajes de error o capturas de pantalla.
8. Eliminación: Cuando una clave cumpla su ciclo de vida o no sea requerida, debe ser destruida mediante algoritmos de sobreescritura segura para evitar su recuperación física o lógica.

## Análisis
La fortaleza de cualquier solución criptográfica recae completamente en la seguridad del manejo de sus claves secretas. Definir reglas claras para cada fase del ciclo de vida asegura que las claves no sean expuestas en repositorios ni manipuladas indebidamente por personal o procesos no autorizados.

## Conclusión
Una política estricta de gestión de claves es el pilar fundamental del cifrado; sin un control riguroso sobre dónde se guardan, quién accede y cuándo se rotan las claves, los mecanismos de cifrado pierden su efectividad defensiva.
