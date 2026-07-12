let allSanctions = [];
let filteredSanctions = [];

// Load data on page load
async function loadData() {
    try {
        const response = await fetch('data/processed/all_sanctions_combined.json');
        const data = await response.json();
        allSanctions = data.items || [];
        filteredSanctions = allSanctions;

        populateFilters();
        displayResults(filteredSanctions);
        updateStats(filteredSanctions);
    } catch (error) {
        console.error('Error loading data:', error);
        document.getElementById('resultsContainer').innerHTML =
            '<p class="error">Error loading data. Please ensure the data file exists.</p>';
    }
}

function populateFilters() {
    // Populate year filter
    const years = [...new Set(allSanctions.map(s => new Date(s.date).getFullYear()))].sort((a, b) => b - a);
    const yearFilter = document.getElementById('yearFilter');
    years.forEach(year => {
        const option = document.createElement('option');
        option.value = year;
        option.textContent = year;
        yearFilter.appendChild(option);
    });

    // Populate action filter
    const actions = [...new Set(allSanctions.map(s => s.action))].sort();
    const actionFilter = document.getElementById('actionFilter');
    actions.forEach(action => {
        const option = document.createElement('option');
        option.value = action;
        option.textContent = action;
        actionFilter.appendChild(option);
    });
}

function updateStats(results) {
    const statsDiv = document.getElementById('browseStats');
    statsDiv.innerHTML = `<p>Total sanctions: <strong>${allSanctions.length}</strong> | Filtered results: <strong>${results.length}</strong></p>`;
}

function displayResults(results) {
    const container = document.getElementById('resultsContainer');

    if (results.length === 0) {
        container.innerHTML = '<p class="no-results">No results found with the selected filters.</p>';
        return;
    }

    const html = results.map(sanction => `
        <div class="sanction-card">
            <h3>${sanction.name}</h3>
            <div class="sanction-meta">
                <span class="badge action-badge">${sanction.action}</span>
                <span class="date">${formatDate(sanction.date)}</span>
                ${sanction.reciprocal ? `<span class="badge reciprocal-badge">Reciprocal: ${sanction.reciprocal}</span>` : ''}
            </div>
            <p class="reason">${sanction.reason}</p>
            ${sanction.effective_date && sanction.effective_date !== sanction.date ?
                `<p class="effective-date">Effective: ${formatDate(sanction.effective_date)}</p>` : ''}
        </div>
    `).join('');

    container.innerHTML = html;
}

function formatDate(dateString) {
    if (!dateString) return 'N/A';
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' });
}

function applyFilters() {
    const yearFilter = document.getElementById('yearFilter').value;
    const actionFilter = document.getElementById('actionFilter').value;
    const reciprocalFilter = document.getElementById('reciprocalFilter').value;

    filteredSanctions = allSanctions.filter(sanction => {
        const yearMatch = !yearFilter || new Date(sanction.date).getFullYear() == yearFilter;
        const actionMatch = !actionFilter || sanction.action === actionFilter;
        let reciprocalMatch = true;

        if (reciprocalFilter === 'yes') {
            reciprocalMatch = sanction.reciprocal && sanction.reciprocal.trim() !== '';
        } else if (reciprocalFilter === 'no') {
            reciprocalMatch = !sanction.reciprocal || sanction.reciprocal.trim() === '';
        }

        return yearMatch && actionMatch && reciprocalMatch;
    });

    displayResults(filteredSanctions);
    updateStats(filteredSanctions);
}

function resetFilters() {
    document.getElementById('yearFilter').value = '';
    document.getElementById('actionFilter').value = '';
    document.getElementById('reciprocalFilter').value = '';
    filteredSanctions = allSanctions;
    displayResults(filteredSanctions);
    updateStats(filteredSanctions);
}

// Event listeners
document.getElementById('yearFilter').addEventListener('change', applyFilters);
document.getElementById('actionFilter').addEventListener('change', applyFilters);
document.getElementById('reciprocalFilter').addEventListener('change', applyFilters);
document.getElementById('resetButton').addEventListener('click', resetFilters);

// Initialize
loadData();
