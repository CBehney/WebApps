// Vape Tracker PWA Application Logic
class VapeTracker {
    constructor() {
        this.dbName = 'VapeTrackerDB';
        this.dbVersion = 1;
        this.storeName = 'vapeSessions';
        this.db = null;
        
        this.init();
    }
    
    async init() {
        await this.initDatabase();
        this.loadData();
        this.setupEventListeners();
        this.updateStats();
    }
    
    async initDatabase() {
        return new Promise((resolve, reject) => {
            const request = indexedDB.open(this.dbName, this.dbVersion);
            
            request.onerror = () => reject(request.error);
            request.onsuccess = () => {
                this.db = request.result;
                resolve();
            };
            
            request.onupgradeneeded = (event) => {
                const db = event.target.result;
                if (!db.objectStoreNames.contains(this.storeName)) {
                    const store = db.createObjectStore(this.storeName, { 
                        keyPath: 'id', 
                        autoIncrement: true 
                    });
                    store.createIndex('timestamp', 'timestamp', { unique: false });
                }
            };
        });
    }
    
    setupEventListeners() {
        const vapeButton = document.getElementById('vapeButton');
        vapeButton.addEventListener('click', () => this.logVapeSession());
        
        // Add touch feedback for mobile
        vapeButton.addEventListener('touchstart', () => {
            vapeButton.style.transform = 'scale(0.95)';
        });
        
        vapeButton.addEventListener('touchend', () => {
            vapeButton.style.transform = 'scale(1)';
        });
    }
    
    async logVapeSession() {
        const timestamp = new Date();
        const session = {
            timestamp: timestamp.getTime(),
            date: timestamp.toISOString().split('T')[0],
            time: timestamp.toLocaleTimeString('en-US', { 
                hour: '2-digit', 
                minute: '2-digit',
                hour12: true 
            })
        };
        
        try {
            await this.saveSession(session);
            this.loadData();
            this.updateStats();
            this.showNotification('Vape session logged!');
        } catch (error) {
            console.error('Error logging session:', error);
            this.showNotification('Error logging session', 'error');
        }
    }
    
    async saveSession(session) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction([this.storeName], 'readwrite');
            const store = transaction.objectStore(this.storeName);
            const request = store.add(session);
            
            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }
    
    async getAllSessions() {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction([this.storeName], 'readonly');
            const store = transaction.objectStore(this.storeName);
            const request = store.getAll();
            
            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }
    
    async deleteSession(id) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction([this.storeName], 'readwrite');
            const store = transaction.objectStore(this.storeName);
            const request = store.delete(id);
            
            request.onsuccess = () => resolve();
            request.onerror = () => reject(request.error);
        });
    }
    
    async loadData() {
        try {
            const sessions = await this.getAllSessions();
            this.displayHistory(sessions);
        } catch (error) {
            console.error('Error loading data:', error);
        }
    }
    
    displayHistory(sessions) {
        const historyList = document.getElementById('historyList');
        
        if (sessions.length === 0) {
            historyList.innerHTML = `
                <div class="empty-state">
                    <p>No vaping sessions recorded yet.</p>
                    <p>Tap the button above to log your first session!</p>
                </div>
            `;
            return;
        }
        
        // Sort sessions by timestamp (newest first)
        sessions.sort((a, b) => b.timestamp - a.timestamp);
        
        const historyHTML = sessions.map(session => `
            <div class="history-item" data-id="${session.id}">
                <div>
                    <div class="history-time">${session.time}</div>
                    <div class="history-date">${this.formatDate(session.timestamp)}</div>
                </div>
                <button class="delete-btn" onclick="vapeTracker.deleteSessionItem(${session.id})">
                    ×
                </button>
            </div>
        `).join('');
        
        historyList.innerHTML = historyHTML;
    }
    
    formatDate(timestamp) {
        const date = new Date(timestamp);
        const today = new Date();
        const yesterday = new Date(today);
        yesterday.setDate(yesterday.getDate() - 1);
        
        if (date.toDateString() === today.toDateString()) {
            return 'Today';
        } else if (date.toDateString() === yesterday.toDateString()) {
            return 'Yesterday';
        } else {
            return date.toLocaleDateString('en-US', { 
                month: 'short', 
                day: 'numeric' 
            });
        }
    }
    
    async deleteSessionItem(id) {
        try {
            await this.deleteSession(id);
            this.loadData();
            this.updateStats();
            this.showNotification('Session deleted');
        } catch (error) {
            console.error('Error deleting session:', error);
            this.showNotification('Error deleting session', 'error');
        }
    }
    
    async updateStats() {
        try {
            const sessions = await this.getAllSessions();
            const now = new Date();
            const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
            const weekAgo = new Date(today.getTime() - (7 * 24 * 60 * 60 * 1000));
            
            const todayCount = sessions.filter(s => 
                new Date(s.timestamp) >= today
            ).length;
            
            const weekCount = sessions.filter(s => 
                new Date(s.timestamp) >= weekAgo
            ).length;
            
            const totalCount = sessions.length;
            
            document.getElementById('todayCount').textContent = todayCount;
            document.getElementById('weekCount').textContent = weekCount;
            document.getElementById('totalCount').textContent = totalCount;
            
        } catch (error) {
            console.error('Error updating stats:', error);
        }
    }
    
    showNotification(message, type = 'success') {
        // Create notification element
        const notification = document.createElement('div');
        notification.style.cssText = `
            position: fixed;
            top: 20px;
            left: 50%;
            transform: translateX(-50%);
            background: ${type === 'error' ? '#f44336' : '#4CAF50'};
            color: white;
            padding: 15px 25px;
            border-radius: 25px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
            z-index: 1000;
            font-weight: 500;
            transition: all 0.3s ease;
        `;
        notification.textContent = message;
        
        document.body.appendChild(notification);
        
        // Animate in
        setTimeout(() => {
            notification.style.transform = 'translateX(-50%) translateY(0)';
            notification.style.opacity = '1';
        }, 100);
        
        // Remove after 3 seconds
        setTimeout(() => {
            notification.style.transform = 'translateX(-50%) translateY(-20px)';
            notification.style.opacity = '0';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.parentNode.removeChild(notification);
                }
            }, 300);
        }, 3000);
    }
}

// Initialize the app when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    window.vapeTracker = new VapeTracker();
});

// Handle offline/online status
window.addEventListener('online', () => {
    console.log('App is online');
});

window.addEventListener('offline', () => {
    console.log('App is offline');
}); 