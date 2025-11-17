let allSanctions = [];

// Load data on page load
async function loadData() {
    try {
        const response = await fetch('data/processed/all_sanctions_combined.json');
        const data = await response.json();
        allSanctions = data.items || [];
        updateStats(allSanctions);
    } catch (error) {
        console.error('Error loading data:', error);
        document.getElementById('resultsContainer').innerHTML =
            '<p class="error">Error loading data. Please ensure the data file exists.</p>';
    }
}

function updateStats(results) {
    const statsDiv = document.getElementById('searchStats');
    statsDiv.innerHTML = `<p>Total sanctions in database: <strong>${allSanctions.length}</strong> | Showing: <strong>${results.length}</strong></p>`;
}

function displayResults(results) {
    const container = document.getElementById('resultsContainer');

    if (results.length === 0) {
        container.innerHTML = '<p class="no-results">No results found.</p>';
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

function searchSanctions(query) {
    if (!query.trim()) {
        displayResults(allSanctions);
        updateStats(allSanctions);
        return;
    }

    const searchTerm = query.toLowerCase();
    const results = allSanctions.filter(sanction =>
        sanction.name.toLowerCase().includes(searchTerm) ||
        sanction.action.toLowerCase().includes(searchTerm) ||
        sanction.reason.toLowerCase().includes(searchTerm) ||
        (sanction.reciprocal && sanction.reciprocal.toLowerCase().includes(searchTerm))
    );

    displayResults(results);
    updateStats(results);
}

// Event listeners
document.getElementById('searchButton').addEventListener('click', () => {
    const query = document.getElementById('searchInput').value;
    searchSanctions(query);
});

document.getElementById('searchInput').addEventListener('keypress', (e) => {
    if (e.key === 'Enter') {
        const query = document.getElementById('searchInput').value;
        searchSanctions(query);
    }
});

// Initialize
loadData();
