let allSanctions = [];
let currentChart = null;

// Load data on page load
async function loadData() {
    try {
        const response = await fetch('data/processed/all_sanctions_combined.json');
        const data = await response.json();
        allSanctions = data.items || [];

        displayActionsList();
    } catch (error) {
        console.error('Error loading data:', error);
        document.getElementById('actionsList').innerHTML =
            '<p class="error">Error loading data. Please ensure the data file exists.</p>';
    }
}

function displayActionsList() {
    // Get unique action types and their counts
    const actionCounts = {};
    allSanctions.forEach(sanction => {
        actionCounts[sanction.action] = (actionCounts[sanction.action] || 0) + 1;
    });

    // Sort by count descending
    const sortedActions = Object.entries(actionCounts)
        .sort((a, b) => b[1] - a[1]);

    const container = document.getElementById('actionsList');
    const html = sortedActions.map(([action, count]) => `
        <button class="action-link" data-action="${action}">
            <span class="action-name">${action}</span>
            <span class="action-count">${count} sanctions</span>
        </button>
    `).join('');

    container.innerHTML = html;

    // Add click listeners
    document.querySelectorAll('.action-link').forEach(button => {
        button.addEventListener('click', () => {
            const action = button.dataset.action;
            document.querySelectorAll('.action-link').forEach(b => b.classList.remove('active'));
            button.classList.add('active');
            showActionChart(action);
        });
    });
}

function showActionChart(actionType) {
    const actionData = allSanctions.filter(s => s.action === actionType);

    // Group by year
    const yearCounts = {};
    actionData.forEach(sanction => {
        const year = new Date(sanction.date).getFullYear();
        yearCounts[year] = (yearCounts[year] || 0) + 1;
    });

    // Get all years in range and fill in zeros
    const years = Object.keys(yearCounts).map(Number).sort();
    const minYear = Math.min(...years);
    const maxYear = Math.max(...years);

    const chartData = [];
    for (let year = minYear; year <= maxYear; year++) {
        chartData.push({
            year: year,
            count: yearCounts[year] || 0
        });
    }

    // Display chart
    const ctx = document.getElementById('actionChart').getContext('2d');

    // Destroy previous chart if exists
    if (currentChart) {
        currentChart.destroy();
    }

    currentChart = new Chart(ctx, {
        type: 'line',
        data: {
            labels: chartData.map(d => d.year),
            datasets: [{
                label: `${actionType} by Year`,
                data: chartData.map(d => d.count),
                borderColor: '#2563eb',
                backgroundColor: 'rgba(37, 99, 235, 0.1)',
                borderWidth: 2,
                fill: true,
                tension: 0.3,
                pointRadius: 5,
                pointHoverRadius: 7,
                pointBackgroundColor: '#2563eb',
                pointBorderColor: '#fff',
                pointBorderWidth: 2
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: true,
                    position: 'top'
                },
                tooltip: {
                    mode: 'index',
                    intersect: false,
                    callbacks: {
                        label: function(context) {
                            return `${context.parsed.y} sanction${context.parsed.y !== 1 ? 's' : ''}`;
                        }
                    }
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    },
                    title: {
                        display: true,
                        text: 'Number of Sanctions'
                    }
                },
                x: {
                    title: {
                        display: true,
                        text: 'Year'
                    }
                }
            }
        }
    });

    // Display action details
    displayActionDetails(actionType, actionData, chartData);

    // Show chart container
    document.getElementById('chartContainer').style.display = 'block';
}

function displayActionDetails(actionType, sanctions, chartData) {
    const container = document.getElementById('actionDetails');

    const totalCount = sanctions.length;
    const avgPerYear = (totalCount / chartData.length).toFixed(1);
    const maxYear = chartData.reduce((max, d) => d.count > max.count ? d : max, chartData[0]);
    const minYear = chartData.reduce((min, d) => d.count < min.count ? d : min, chartData[0]);

    // Check for reciprocal sanctions
    const reciprocalCount = sanctions.filter(s => s.reciprocal && s.reciprocal.trim() !== '').length;

    const html = `
        <h3>${actionType}</h3>
        <div class="stats-grid">
            <div class="stat-box">
                <div class="stat-label">Total Sanctions</div>
                <div class="stat-value">${totalCount}</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Average per Year</div>
                <div class="stat-value">${avgPerYear}</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Peak Year</div>
                <div class="stat-value">${maxYear.year} (${maxYear.count})</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Lowest Year</div>
                <div class="stat-value">${minYear.year} (${minYear.count})</div>
            </div>
            ${reciprocalCount > 0 ? `
            <div class="stat-box">
                <div class="stat-label">Reciprocal Sanctions</div>
                <div class="stat-value">${reciprocalCount} (${((reciprocalCount/totalCount)*100).toFixed(1)}%)</div>
            </div>
            ` : ''}
        </div>
    `;

    container.innerHTML = html;
    container.style.display = 'block';
}

// Initialize
loadData();
