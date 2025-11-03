/**
 * Reporte de Replicación - Kumar & Liang (2024)
 * Autor: Samuel Suesca Rios
 * Fecha: Octubre 2025
 *
 * Este archivo maneja:
 * - Navegación entre tabs con carga dinámica
 * - Renderizado de gráficos Plotly
 * - Manipulación de tablas con datos embebidos
 * - Responsive design handlers
 */

// =============================================================================
// Tab Navigation con Carga Dinámica
// =============================================================================

/**
 * Muestra un tab específico cargando su contenido dinámicamente
 * @param {string} tabName - ID del tab a mostrar
 * @param {Event} event - Evento del click (opcional)
 */
async function showTab(tabName, event) {
    // Ocultar todos los tabs
    const tabs = document.querySelectorAll('.tab-content');
    tabs.forEach(tab => tab.classList.remove('active'));

    // Desactivar todos los botones
    const buttons = document.querySelectorAll('.tab-button');
    buttons.forEach(btn => btn.classList.remove('active'));

    // Activar el botón clickeado
    if (event && event.target) {
        event.target.classList.add('active');
    }

    // Obtener el contenedor del tab
    const tabContainer = document.getElementById(tabName);

    // Si el tab ya está cargado, solo mostrarlo
    if (tabContainer.dataset.loaded === 'true') {
        tabContainer.classList.add('active');

        // Reajustar gráficos Plotly
        setTimeout(() => resizePlotlyGraphs(), 350);
        return;
    }

    // Mostrar indicador de carga
    tabContainer.innerHTML = '<div class="loading">Cargando contenido...</div>';
    tabContainer.classList.add('active');

    try {
        // Cargar HTML parcial del tab
        const response = await fetch(`partials/${tabName}.html`);

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const html = await response.text();
        tabContainer.innerHTML = html;
        tabContainer.dataset.loaded = 'true';

        // Inicializar contenido específico del tab después de cargar
        await initializeTabContent(tabName);

    } catch (error) {
        console.error(`Error cargando tab ${tabName}:`, error);
        tabContainer.innerHTML = `
            <div class="card">
                <div class="alert alert-danger">
                    <strong>Error:</strong> No se pudo cargar el contenido de esta sección.
                    Por favor, intenta recargar la página.
                </div>
            </div>
        `;
    }

    // Reajustar gráficos después de cargar
    setTimeout(() => resizePlotlyGraphs(), 350);
}

/**
 * Inicializa el contenido específico de cada tab después de cargarlo
 * @param {string} tabName - ID del tab
 */
async function initializeTabContent(tabName) {
    switch(tabName) {
        case 'resultados':
            loadData();
            loadHeterogeneity();
            break;
        case 'eda':
            loadBalanceTableEDA();
            loadFaltantesTable();
            loadDistribucións();
            loadDensidadPlot();
            break;
        case 'mapas':
            initializeMapNavigation();
            break;
        default:
            // No requiere inicialización especial
            break;
    }
}

/**
 * Inicializa la navegación entre subsecciones de mapas
 */
function initializeMapNavigation() {
    const mapNavButtons = document.querySelectorAll('.map-nav-button');

    mapNavButtons.forEach(button => {
        button.addEventListener('click', function() {
            const targetSection = this.getAttribute('data-map-section');

            // Remove active class from all buttons and sections
            mapNavButtons.forEach(btn => btn.classList.remove('active'));
            document.querySelectorAll('.map-section').forEach(section => {
                section.classList.remove('active');
            });

            // Add active class to clicked button and target section
            this.classList.add('active');
            const targetElement = document.getElementById('map-' + targetSection);
            if (targetElement) {
                targetElement.classList.add('active');
            }
        });
    });
}

// =============================================================================
// Funciones de Carga de Datos y Visualizaciones
// =============================================================================

/**
 * Carga y renderiza los gráficos principales de serie de tiempo
 */
function loadData() {
    try {
        const data = lfprTimeseries;
        const filteredData = data.filter(d => d.year >= 1992 && d.year <= 2007);

        // Gráfico principal: Texas vs Resto de US
        const trace1 = {
            x: filteredData.map(d => d.year),
            y: filteredData.map(d => d.lfpr_tx),
            name: 'Texas (tratamiento)',
            type: 'scatter',
            mode: 'lines+markers',
            line: {color: 'rgb(227, 26, 28)', width: 3},
            marker: {size: 8}
        };

        const trace2 = {
            x: filteredData.map(d => d.year),
            y: filteredData.map(d => d.lfpr_us),
            name: 'Resto de US (control)',
            type: 'scatter',
            mode: 'lines+markers',
            line: {color: 'rgb(51, 160, 44)', width: 2, dash: 'dash'},
            marker: {size: 6}
        };

        const layout1 = {
            title: 'Tasa de Participación Laboral: Texas vs Resto de US',
            xaxis: {title: 'Año', dtick: 2},
            yaxis: {title: 'LFPR (%)', range: [64, 70]},
            shapes: [
                {type: 'line', x0: 1997.5, x1: 1997.5, y0: 64, y1: 70,
                 line: {color: 'gray', width: 2, dash: 'dash'}},
                {type: 'line', x0: 2003.5, x1: 2003.5, y0: 64, y1: 70,
                 line: {color: 'gray', width: 2, dash: 'dash'}}
            ],
            annotations: [
                {x: 1997.5, y: 69.5, text: 'HEL ←', showarrow: false, xanchor: 'left'},
                {x: 2003.5, y: 69.5, text: 'HELOC ←', showarrow: false, xanchor: 'left'}
            ],
            hovermode: 'x unified',
            autosize: true
        };

        Plotly.newPlot('mainPlot', [trace1, trace2], layout1, {responsive: true, displaylogo: false});

        // Gráfico de diferencias
        const trace3 = {
            x: filteredData.map(d => d.year),
            y: filteredData.map(d => d.diff_lfpr),
            name: 'Diferencia (TX - US)',
            type: 'scatter',
            mode: 'lines+markers',
            line: {color: 'rgb(178, 24, 43)', width: 3},
            marker: {size: 8}
        };

        const layout2 = {
            title: 'Brecha Texas - Resto de US',
            xaxis: {title: 'Año', dtick: 2},
            yaxis: {title: 'Diferencia en LFPR (pp)'},
            shapes: [
                {type: 'line', x0: 1992, x1: 2007, y0: 0, y1: 0,
                 line: {color: 'gray', width: 1}},
                {type: 'line', x0: 1997.5, x1: 1997.5, y0: -2, y1: 3.5,
                 line: {color: 'gray', width: 2, dash: 'dash'}},
                {type: 'line', x0: 2003.5, x1: 2003.5, y0: -2, y1: 3.5,
                 line: {color: 'gray', width: 2, dash: 'dash'}}
            ],
            hovermode: 'x unified',
            autosize: true
        };

        Plotly.newPlot('diffPlot', [trace3], layout2, {responsive: true, displayModeBar: true, displaylogo: false});

    } catch (error) {
        console.error('Error cargando data:', error);
    }
}

/**
 * Carga gráficos de heterogeneidad por género y edad
 */
function loadHeterogeneity() {
    try {
        const genderData = heteroGender;
        const periods = ['Pre', 'HEL', 'HELOC'];

        const maleData = genderData.filter(d => d.gender === 'Male' && d.inlf_tx !== undefined);
        const femaleData = genderData.filter(d => d.gender === 'Female' && d.inlf_tx !== undefined);

        // Gráfico por género
        const trace1 = {
            x: periods.slice(0, maleData.length),
            y: maleData.map(d => d.inlf_tx * 100),
            name: 'Hombres',
            type: 'bar',
            marker: {color: 'rgb(106, 61, 154)'}
        };

        const trace2 = {
            x: periods.slice(0, femaleData.length),
            y: femaleData.map(d => d.inlf_tx * 100),
            name: 'Mujeres',
            type: 'bar',
            marker: {color: 'rgb(202, 178, 214)'}
        };

        const layoutGender = {
            title: 'LFPR en Texas por Género y Período',
            xaxis: {title: 'Período'},
            yaxis: {title: 'LFPR (%)'},
            barmode: 'group',
            autosize: true
        };

        Plotly.newPlot('genderPlot', [trace1, trace2], layoutGender, {responsive: true, displaylogo: false});

        // Gráfico por edad
        const ageData = heteroAge;
        const age1 = ageData.filter(d => d.age_group === '16-24' && d.inlf_tx !== undefined);
        const age2 = ageData.filter(d => d.age_group === '25-54' && d.inlf_tx !== undefined);
        const age3 = ageData.filter(d => d.age_group === '55+' && d.inlf_tx !== undefined);

        const traceEdad1 = {
            x: periods.slice(0, age1.length),
            y: age1.map(d => d.inlf_tx * 100),
            name: '16-24',
            type: 'bar',
            marker: {color: 'rgb(158, 202, 225)'}
        };

        const traceEdad2 = {
            x: periods.slice(0, age2.length),
            y: age2.map(d => d.inlf_tx * 100),
            name: '25-54',
            type: 'bar',
            marker: {color: 'rgb(49, 130, 189)'}
        };

        const traceEdad3 = {
            x: periods.slice(0, age3.length),
            y: age3.map(d => d.inlf_tx * 100),
            name: '55+',
            type: 'bar',
            marker: {color: 'rgb(8, 48, 107)'}
        };

        const layoutEdad = {
            title: 'LFPR en Texas por Edad y Período',
            xaxis: {title: 'Período'},
            yaxis: {title: 'LFPR (%)'},
            barmode: 'group',
            autosize: true
        };

        Plotly.newPlot('agePlot', [traceEdad1, traceEdad2, traceEdad3], layoutEdad, {responsive: true, displaylogo: false});

    } catch (error) {
        console.error('Error cargando heterogeneity data:', error);
    }
}

/**
 * Carga tabla de balance pre-tratamiento para el tab EDA
 */
function loadBalanceTableEDA() {
    try {
        const data = balanceData;
        const txData = data.find(d => d.group === 'Texas');
        const usData = data.find(d => d.group === 'Rest of US');

        let pvalues = {};
        pvaluesData.forEach(row => {
            pvalues[row.variable] = row.pvalue;
        });

        function getStars(pval) {
            if (pval === undefined) return 'n/a';
            if (pval < 0.01) return '***';
            if (pval < 0.05) return '**';
            if (pval < 0.10) return '*';
            return 'n.s.';
        }

        const variables = [
            {key: 'lfpr', name: 'LFPR', isPct: true},
            {key: 'lnrahem', name: 'Log wage', isPct: false},
            {key: 'sttaxr', name: 'Tax rate', isPct: true},
            {key: 'lnhpifhfa', name: 'Log HPI', isPct: false},
            {key: 'age', name: 'Edad', isPct: false},
            {key: 'female', name: 'Mujeres', isPct: true},
            {key: 'white', name: 'White', isPct: true},
            {key: 'black', name: 'Black', isPct: true}
        ];

        let tableHTML = '';
        variables.forEach(v => {
            const txVal = txData[v.key];
            const usVal = usData[v.key];
            const diff = txVal - usVal;
            const pval = pvalues[v.key];

            const txStr = v.isPct ? (txVal * 100).toFixed(2) + '%' : txVal.toFixed(2);
            const usStr = v.isPct ? (usVal * 100).toFixed(2) + '%' : usVal.toFixed(2);
            const diffStr = v.isPct ? (diff * 100).toFixed(2) + ' pp' : diff.toFixed(2);
            const pvalStr = pval !== undefined ? pval.toFixed(3) : 'n/a';
            const stars = getStars(pval);

            tableHTML += `<tr>
                <td><code>${v.key}</code> ${v.name}</td>
                <td>${txStr}</td>
                <td>${usStr}</td>
                <td>${diffStr}</td>
                <td>${pvalStr}</td>
                <td><strong>${stars}</strong></td>
            </tr>`;
        });

        document.querySelector('#balanceTableEDA tbody').innerHTML = tableHTML;

    } catch (error) {
        console.error('Error cargando balance data:', error);
    }
}

/**
 * Carga tabla de valores faltantes
 */
function loadFaltantesTable() {
    try {
        const data = missingsData;

        let tableHTML = '';
        data.forEach(row => {
            const action = row.pct_missing === 0 ? '✅ Completo' :
                           row.pct_missing < 5 ? '⚠️ Revisar' : '❌ Crítico';
            tableHTML += `<tr>
                <td><code>${row.variable}</code></td>
                <td>${row.n_missing}</td>
                <td>${row.pct_missing.toFixed(2)}%</td>
                <td>${action}</td>
            </tr>`;
        });

        document.querySelector('#missingsTable tbody').innerHTML = tableHTML;

    } catch (error) {
        console.error('Error cargando missings data:', error);
        document.querySelector('#missingsTable tbody').innerHTML =
            '<tr><td colspan="4" style="text-align: center; color: red;">Error cargando datos</td></tr>';
    }
}

/**
 * Carga histogramas de distribuciones de variables
 */
function loadDistribucións() {
    try {
        const data = distributionsData;
        const variables = ['lfpr', 'lnrahem', 'sttaxr', 'lnhpifhfa', 'age'];
        const titles = {
            lfpr: 'Tasa de Participación Laboral',
            lnrahem: 'Log Salario Promedio por Hora',
            sttaxr: 'Tasa Impositiva Estatal',
            lnhpifhfa: 'Log Índice de Precios de Vivienda',
            age: 'Edad'
        };

        const container = document.getElementById('distributionPlots');
        container.innerHTML = '';

        variables.forEach(varName => {
            const values = data.map(d => d[varName]).filter(v => v !== null && !isNaN(v));

            const plotDiv = document.createElement('div');
            plotDiv.style.width = '100%';
            plotDiv.style.marginBottom = '20px';
            container.appendChild(plotDiv);

            const trace = {
                x: values,
                type: 'histogram',
                nbinsx: 30,
                marker: {
                    color: 'rgba(102, 126, 234, 0.7)',
                    line: {
                        color: 'rgba(102, 126, 234, 1)',
                        width: 1
                    }
                }
            };

            const layout = {
                title: titles[varName],
                xaxis: { title: varName, autorange: true },
                yaxis: { title: 'Frecuencia', autorange: true },
                bargap: 0.05,
                height: 350,
                autosize: true,
                margin: { l: 60, r: 20, t: 50, b: 50 }
            };

            const config = {
                displayModeBar: true,
                displaylogo: false,
                scrollZoom: false,
                responsive: true,
                modeBarButtonsToRemove: ['pan2d', 'lasso2d', 'select2d']
            };

            Plotly.newPlot(plotDiv, [trace], layout, config);
        });

    } catch (error) {
        console.error('Error cargando distributions:', error);
        document.getElementById('distributionPlots').innerHTML =
            '<p style="color: red;">Error cargando distribuciones</p>';
    }
}

/**
 * Carga boxplot de LFPR por período
 */
function loadDensidadPlot() {
    loadBoxPlotLFPR();
}

/**
 * Renderiza boxplot detallado de LFPR
 */
function loadBoxPlotLFPR() {
    try {
        const data = densityData;
        const traces = [];
        const colors = {
            1: 'rgba(255, 99, 71, 0.6)',
            2: 'rgba(255, 205, 86, 0.6)',
            3: 'rgba(153, 102, 255, 0.6)'
        };

        const periodLabels = {
            1: 'Pre-HEL (1992–1997)',
            2: 'Post-HEL (1998–2003)',
            3: 'Post-HELOC (2004–2007)'
        };

        ['Texas', 'Rest of US'].forEach(group => {
            [1, 2, 3].forEach(period => {
                const subset = data.filter(d =>
                    d.period === period &&
                    (d.texas === group || d.texas === (group === 'Texas' ? 1 : 0))
                );
                if (subset.length > 0) {
                    traces.push({
                        y: subset.map(d => parseFloat(d.lfpr)),
                        type: 'box',
                        name: `${group} - ${periodLabels[period]}`,
                        marker: { color: colors[period] },
                        boxpoints: 'outliers',
                        jitter: 0.4,
                        whiskerwidth: 0.2,
                        opacity: 0.7
                    });
                }
            });
        });

        const layout = {
            title: 'Distribución y Valores Atípicos del LFPR por Período',
            yaxis: {
                title: 'Tasa de Participación Laboral (LFPR, %)',
                range: [50, 80],
                zeroline: false
            },
            boxmode: 'group',
            showlegend: false,
            height: 500,
            autosize: true,
            margin: { l: 70, r: 30, t: 70, b: 180 },
            xaxis: {
                tickangle: -35,
                automargin: true,
                tickfont: { size: 11 },
                title: ''
            },
            plot_bgcolor: 'rgba(0,0,0,0)',
            paper_bgcolor: 'rgba(0,0,0,0)'
        };

        const config = {
            responsive: true,
            displaylogo: false,
            modeBarButtonsToRemove: ['pan2d', 'lasso2d', 'select2d']
        };

        Plotly.newPlot('densityPlot', traces, layout, config);

    } catch (error) {
        console.error('Error cargando boxplot:', error);
        document.getElementById('densityPlot').innerHTML =
            '<p style="color: red;">Error cargando gráfico de boxplot</p>';
    }
}

// =============================================================================
// Utilidades y Helpers
// =============================================================================

/**
 * Reajusta todos los gráficos Plotly cuando cambia el tamaño
 */
function resizePlotlyGraphs() {
    document.querySelectorAll('.js-plotly-plot').forEach(plot => {
        Plotly.Plots.resize(plot);
    });
}

/**
 * Mapea texto de botones a IDs de tabs
 */
function getTabNameFromButton(buttonText) {
    const mapping = {
        'Overview': 'overview',
        'Seguimiento de Replicación': 'tracker',
        'Conjuntos de Datos': 'datasets',
        'EDA y Calidad': 'eda',
        'Mapas': 'mapas',
        'Resultados': 'resultados',
        'Análisis Crítico': 'analisis',
        'Extensiones': 'extensiones',
        'Profundización del Paper': 'extensiones',  // Nuevo nombre para tab de extensiones
        'Metodología': 'metodologia'
    };

    for (const [key, value] of Object.entries(mapping)) {
        if (buttonText.includes(key)) {
            return value;
        }
    }
    return 'overview';
}

// =============================================================================
// Inicialización al Cargar la Página
// =============================================================================

window.addEventListener('load', () => {
    // Setup tab buttons
    document.querySelectorAll('.tab-button').forEach(button => {
        button.addEventListener('click', (e) => {
            // Usar data-tab directamente en lugar de textContent
            const tabName = e.target.getAttribute('data-tab') || getTabNameFromButton(e.target.textContent);
            showTab(tabName, e);
        });
    });

    // El tab Overview ya está pre-cargado en el HTML, solo inicializarlo
    document.getElementById('overview').dataset.loaded = 'true';

    // Ajuste inicial tras renderizar
    setTimeout(() => resizePlotlyGraphs(), 700);

    // Reajuste automático al redimensionar ventana
    window.addEventListener('resize', () => {
        resizePlotlyGraphs();
    });
});
