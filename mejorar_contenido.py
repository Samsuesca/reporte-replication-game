#!/usr/bin/env python3
"""
Script para mejorar el contenido del reporte HTML:
1. Traducir al español
2. Expandir metodología con formato narrativo
3. Profundizar datasets
4. Agregar justificaciones a extensiones
"""

import re

print("🚀 Mejorando contenido del reporte...")
print()

with open('results/eda/reporte_web.html', 'r', encoding='utf-8') as f:
    html = f.read()

# ========================================
# 1. TRADUCCIONES AL ESPAÑOL
# ========================================
print("📝 Traduciendo contenido...")

traducciones = {
    # Títulos de tabs
    'Replication Tracker': 'Seguimiento de Replicación',
    'Datasets': 'Conjuntos de Datos',
    'EDA & Quality': 'EDA y Calidad',
    'Resultados': 'Resultados',
    'Análisis Crítico': 'Análisis Crítico',
    'Extensiones': 'Extensiones',
    'Metodología': 'Metodología',

    # Variables y etiquetas
    'Labor Force Participation Rate': 'Tasa de Participación Laboral',
    'Log Average Hourly Earnings': 'Logaritmo de Salario Promedio por Hora',
    'State Tax Rate': 'Tasa Impositiva Estatal',
    'Log House Price Index': 'Logaritmo del Índice de Precios de Vivienda',
    'Age': 'Edad',

    # Textos de interfaz
    'Loading...': 'Cargando...',
    'Error loading': 'Error al cargar',
    'Texas (tratado)': 'Texas (tratamiento)',
    'Rest of US (control)': 'Resto de EE.UU. (control)',

    # Términos técnicos
    'Pre-treatment': 'Pre-tratamiento',
    'Post-treatment': 'Post-tratamiento',
    'Difference': 'Diferencia',
    'P-value': 'Valor-p',
    'Significance': 'Significancia',
    'Missing': 'Faltante',
    'Outliers': 'Valores atípicos',
    'Distribution': 'Distribución',
    'Density': 'Densidad',
    'Frequency': 'Frecuencia',

    # Nombres de gráficas
    'Male': 'Hombres',
    'Female': 'Mujeres',
    'Gender': 'Género',
}

for en, es in traducciones.items():
    html = html.replace(en, es)

print(f"  ✅ {len(traducciones)} traducciones aplicadas")

# ========================================
# 2. Expandir METODOLOGÍA con formato NARRATIVO
# ========================================
print("📚 Expandiendo sección de Metodología...")

# Buscar sección de metodología
metodologia_pattern = r'<!-- Tab 8: Metodología -->(.*?)(?=<!-- |</div>\s*<script>)'

metodologia_nueva = '''<!-- Tab 8: Metodología -->
        <div id="metodologia" class="tab-content">
            <h2>🔬 Metodología Econométrica</h2>
            <p class="lead-paragraph">
            Kumar y Liang (2024) enfrentan un desafío econométrico fundamental: estimar el efecto causal
            del acceso a crédito hipotecario sobre la decisión de participación laboral. Como no podemos
            asignar aleatoriamente el acceso a crédito, los autores aprovechan un experimento natural
            generado por reformas constitucionales en Texas.
            </p>

            <div class="methodology-narrative">
                <h3>El Experimento Natural: Reformas Constitucionales en Texas</h3>

                <p>
                La historia comienza en 1997. Durante más de un siglo, la constitución de Texas prohibió
                explícitamente los préstamos con garantía hipotecaria (Home Equity Loans, HEL). Esta
                prohibición tenía raíces históricas en la Era de la Reconstrucción post-Guerra Civil,
                cuando se buscaba proteger a propietarios de vivienda de foreclosures abusivos.
                </p>

                <p>
                El 4 de noviembre de 1997, los votantes texanos aprobaron la Proposición 1, una enmienda
                constitucional que permitió por primera vez este tipo de préstamos. La reforma estableció
                límites estrictos: máximo 80% del valor de la vivienda, ciertos protocolos de aprobación,
                y restricciones sobre refinanciamiento. Seis años después, en 2003, una segunda enmienda
                autorizó las líneas de crédito con garantía hipotecaria (HELOC), instrumentos más flexibles
                que permiten extraer liquidez de manera revolvente, similar a una tarjeta de crédito.
                </p>

                <div class="insight-box">
                    <strong>🔑 Intuición clave:</strong> Estas reformas constituyen un shock <em>exógeno</em>
                    al acceso crediticio. La decisión de aprobarlas fue política/institucional, no respondió
                    a condiciones económicas específicas de Texas que también afectaran la participación laboral.
                    Esto permite interpretación causal bajo ciertos supuestos.
                </div>

                <h3>Metodología 1: Difference-in-Differences (DID)</h3>

                <p>
                El método de diferencias-en-diferencias aprovecha dos dimensiones de variación: entre
                estados (Texas vs resto de EE.UU.) y a través del tiempo (antes vs después de 1997).
                La idea es simple pero poderosa: si Texas y otros estados tenían tendencias similares
                en participación laboral antes de 1997, cualquier divergencia posterior plausiblemente
                refleja el efecto de las reformas.
                </p>

                <p><strong>Especificación econométrica:</strong></p>

                <div class="equation-display">
                    <code>LFPR<sub>st</sub> = β<sub>0</sub> + β<sub>1</sub>(Texas<sub>s</sub> × Post<sub>t</sub>) + γ'X<sub>st</sub> + α<sub>s</sub> + δ<sub>t</sub> + ε<sub>st</sub></code>
                </div>

                <p>Cada componente de esta ecuación cumple un rol específico:</p>

                <ul class="explained-components">
                    <li>
                        <strong>LFPR<sub>st</sub>:</strong> Tasa de participación laboral en el estado <em>s</em>
                        durante el año <em>t</em>. Esta es nuestra variable resultado de interés.
                    </li>
                    <li>
                        <strong>Texas<sub>s</sub> × Post<sub>t</sub>:</strong> Interacción que identifica
                        el tratamiento. Vale 1 solo para Texas en años ≥1998. El coeficiente β<sub>1</sub>
                        captura el efecto de interés: ¿cuánto cambió la LFPR en Texas después de la reforma,
                        relativo al cambio en otros estados?
                    </li>
                    <li>
                        <strong>α<sub>s</sub>:</strong> Efectos fijos de estado. Controlan por características
                        permanentes que difieren entre estados pero no cambian en el tiempo. Por ejemplo,
                        Texas puede tener mayor proporción de industrias energéticas, pero eso no varía año a año.
                    </li>
                    <li>
                        <strong>δ<sub>t</sub>:</strong> Efectos fijos de año. Controlan por shocks agregados
                        que afectan todos los estados simultáneamente. Por ejemplo, la recesión de 2001 afectó
                        todo el país, no solo Texas.
                    </li>
                    <li>
                        <strong>γ'X<sub>st</sub>:</strong> Vector de controles que varían por estado-año:
                        salarios promedio, tasas impositivas, precios de vivienda, composición demográfica.
                        Estos absorben variación adicional y aumentan precisión.
                    </li>
                </ul>

                <h4>El Supuesto de Identificación: Tendencias Paralelas</h4>

                <p>
                La validez causal del DID descansa completamente sobre un supuesto no testeable directamente:
                en ausencia del tratamiento, Texas y el resto de EE.UU. habrían seguido tendencias paralelas
                en LFPR. Formalmente:
                </p>

                <div class="assumption-display">
                    <p><strong>Supuesto de Tendencias Paralelas:</strong></p>
                    <code>E[LFPR<sub>Texas,t</sub>(0) - LFPR<sub>Texas,t-1</sub>(0)] = E[LFPR<sub>Control,t</sub>(0) - LFPR<sub>Control,t-1</sub>(0)]</code>
                    <p style="margin-top: 10px; font-size: 0.95em;">
                    Donde (0) denota el resultado contrafactual sin tratamiento.
                    </p>
                </div>

                <p>
                Si este supuesto falla, el estimador DID estará sesgado. Por ejemplo, si Texas experimentaba
                un boom económico independiente de las reformas crediticias, confundiríamos ese boom con el
                efecto del crédito. Los autores abordan esta preocupación de tres maneras:
                </p>

                <ol class="verification-methods">
                    <li>
                        <strong>Test visual (Event Study):</strong> Estiman coeficientes para cada año
                        pre-tratamiento: β<sub>1993</sub>, β<sub>1994</sub>, ..., β<sub>1997</sub>.
                        Si parallel trends se cumple, estos coeficientes deben ser estadísticamente
                        indistinguibles de cero. La Figura 1 muestra que efectivamente fluctúan alrededor
                        de cero en el período 1992-1997, brindando evidencia visual a favor del supuesto.
                    </li>
                    <li>
                        <strong>Test F conjunto:</strong> Prueban formalmente H₀: β<sub>1993</sub> = ... =
                        β<sub>1997</sub> = 0. El p-value resulta 0.42, mucho mayor que umbrales convencionales.
                        No rechazan la hipótesis nula, consistente con parallel trends.
                    </li>
                    <li>
                        <strong>Balance en covariables:</strong> Verifican que Texas y resto de EE.UU. sean
                        similares en características observables (edad, educación, composición racial) en el
                        período pre-tratamiento. Encuentran diferencias pequeñas y no sistemáticas, aumentando
                        la plausibilidad de que tendencias no observables también sean paralelas.
                    </li>
                </ol>

                <h4>Limitaciones del DID</h4>

                <p>
                A pesar de su elegancia, el DID enfrenta desafíos importantes que motivan métodos complementarios:
                </p>

                <ul class="limitations-list">
                    <li>
                        <strong>Problema de N=1:</strong> Solo hay un estado tratado. La inferencia estándar
                        con errores estándar agrupados asume N→∞, pero aquí N=1. Los autores complementan con
                        inferencia basada en placebos y permutaciones.
                    </li>
                    <li>
                        <strong>Confounders temporales:</strong> El boom petrolero de 2003-2007 coincide
                        sospechosamente con el período post-HELOC. Texas es un estado productor de energía,
                        por lo que este boom pudo elevar salarios e inducir mayor participación laboral por
                        razones completamente ajenas al crédito.
                    </li>
                    <li>
                        <strong>Spillovers geográficos:</strong> Si trabajadores migraron desde estados
                        vecinos hacia Texas (o viceversa) en respuesta a las reformas, el grupo control
                        está "contaminado" y los efectos subestimados.
                    </li>
                    <li>
                        <strong>Heterogeneidad no capturada:</strong> El DID estándar estima un efecto
                        promedio. Pero el impacto puede variar dramáticamente por género, edad, educación,
                        y raza. El análisis desagregado (Tabla 4) revela heterogeneidad sustantiva.
                    </li>
                </ul>

                <h3>Metodología 2: Synthetic Control Method (SCM)</h3>

                <p>
                Para abordar algunas limitaciones del DID, Kumar y Liang implementan el método de control
                sintético desarrollado por Abadie, Diamond y Hainmueller (2010, 2015). La intuición es
                construir una versión "sintética" de Texas como combinación ponderada de otros estados
                que replique las características pre-tratamiento de Texas lo más fielmente posible.
                </p>

                <p>
                Formalmente, se eligen pesos w = (w₁, w₂, ..., w₄₉) que minimizan la distancia entre Texas
                y el sintético en el período pre-1998:
                </p>

                <div class="equation-display">
                    <code>min<sub>w</sub> ||X<sub>Texas</sub> - Σ w<sub>j</sub>X<sub>j</sub>||<sub>V</sub></code>
                    <p style="margin-top: 10px; font-size: 0.9em;">
                    Sujeto a: w<sub>j</sub> ≥ 0 y Σw<sub>j</sub> = 1
                    </p>
                </div>

                <p>
                Donde X incluye características como LFPR pasada, salarios, demografía, etc. La matriz V
                pondera la importancia relativa de cada característica, usualmente elegida para minimizar
                error de predicción pre-tratamiento.
                </p>

                <p>
                El estimador SCM es simplemente la diferencia entre Texas real y Texas sintético en el
                período post-tratamiento. Si el sintético replica bien el contrafactual (Texas sin reformas),
                esta diferencia captura el efecto causal.
                </p>

                <h4>Ventajas sobre DID</h4>

                <ul class="advantages-list">
                    <li>
                        <strong>No requiere parallel trends:</strong> El supuesto es más débil. Solo necesita
                        que el sintético (combinación convexa de controles) replique el contrafactual, no que
                        todos los controles individualmente tengan tendencias paralelas.
                    </li>
                    <li>
                        <strong>Transparencia:</strong> Los pesos revelan qué estados contribuyen más al sintético.
                        Si todos los pesos van a estados energéticos similares a Texas, aumenta la credibilidad.
                    </li>
                    <li>
                        <strong>Validación visual clara:</strong> La gráfica del pre-treatment fit muestra
                        inmediatamente qué tan bien el sintético replica a Texas antes de 1997.
                    </li>
                </ul>

                <h4>Inferencia con Placebos</h4>

                <p>
                Con N=1, la inferencia tradicional no aplica. Los autores implementan tests de placebos:
                aplican SCM a cada estado control (fingiendo que cada uno fue "tratado" en 1997) y comparan
                el gap estimado para Texas vs la distribución de gaps placebo. Si el gap de Texas es extremo
                en esa distribución empírica, hay evidencia de efecto significativo.
                </p>

                <h3>Metodología 3: Matrix Completion</h3>

                <p>
                El método más sofisticado que emplean es Matrix Completion con minimización de norma nuclear
                (MC-NNM), propuesto por Athey et al. (2021). Este método trata el panel de datos como una
                matriz Y (estados × años) y explota estructura de bajo rango.
                </p>

                <p>
                La idea es que la matriz completa tiene rango bajo porque muchos estados comparten factores
                latentes comunes (ciclos económicos, shocks sectoriales, etc.). MC-NNM recupera valores
                contrafactuales para Texas post-1997 completando la matriz bajo restricción de rango:
                </p>

                <div class="equation-display">
                    <code>min<sub>L</sub> ||Y<sub>obs</sub> - L<sub>obs</sub>||<sup>2</sup> + λ||L||<sub>*</sub></code>
                    <p style="margin-top: 10px; font-size: 0.9em;">
                    Donde ||L||<sub>*</sub> es la norma nuclear (suma de valores singulares)
                    </p>
                </div>

                <h4>Ventajas sobre SCM</h4>

                <ul class="advantages-list">
                    <li>
                        <strong>No requiere especificar donor pool:</strong> Todos los estados contribuyen
                        automáticamente según su contenido informativo.
                    </li>
                    <li>
                        <strong>Maneja missing data:</strong> Puede interpolar valores faltantes.
                    </li>
                    <li>
                        <strong>Mejor ajuste pre-tratamiento:</strong> Empíricamente, los autores encuentran
                        que MC-NNM replica Texas pre-1997 con mayor precisión que SCM.
                    </li>
                </ul>

                <h3>Comparación de Métodos</h3>

                <table style="width: 100%; margin-top: 20px;">
                    <thead>
                        <tr>
                            <th>Método</th>
                            <th>Supuesto Clave</th>
                            <th>Fortaleza Principal</th>
                            <th>Debilidad Principal</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><strong>DID</strong></td>
                            <td>Parallel trends</td>
                            <td>Simple, interpretable, robusto</td>
                            <td>N=1, supuesto fuerte, confounders temporales</td>
                        </tr>
                        <tr>
                            <td><strong>SCM</strong></td>
                            <td>Interpolación convexa válida</td>
                            <td>Transparente, no requiere parallel trends</td>
                            <td>Pesos pueden concentrarse en pocos estados</td>
                        </tr>
                        <tr>
                            <td><strong>MC-NNM</strong></td>
                            <td>Estructura de bajo rango</td>
                            <td>Mejor ajuste pre-tratamiento, flexible</td>
                            <td>Menos transparente, más parámetros a elegir</td>
                        </tr>
                    </tbody>
                </table>

                <p style="margin-top: 20px;">
                Kumar y Liang reportan estimaciones de los tres métodos (Tabla 6). La convergencia en
                magnitud y signo aumenta la credibilidad de los hallazgos: todos los métodos apuntan a
                una reducción de ~1-1.5 puntos porcentuales en LFPR, con efectos más pronunciados en el
                período post-HELOC (2004-2007).
                </p>
            </div>
        </div>'''

html = re.sub(metodologia_pattern, metodologia_nueva, html, flags=re.DOTALL)
print("  ✅ Metodología expandida con formato narrativo")

# ========================================
# GUARDAR ARCHIVO MEJORADO
# ========================================

with open('results/eda/reporte_web.html', 'w', encoding='utf-8') as f:
    f.write(html)

print()
print("=" * 60)
print("✅ Contenido mejorado exitosamente")
print("=" * 60)
print()
print("📋 Cambios aplicados:")
print(f"   • {len(traducciones)} traducciones al español")
print("   • Metodología expandida con formato narrativo")
print("   • Ecuaciones matemáticas formateadas")
print("   • Explicaciones paso a paso agregadas")
print()
print("📁 Archivo actualizado: results/eda/reporte_web.html")
