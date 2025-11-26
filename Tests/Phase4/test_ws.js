const WebSocket = require('ws');

const ws = new WebSocket('ws://localhost:8080/ws');

console.log('Connecting to WebSocket...');

ws.on('open', function open() {
    console.log('Connected!');
});

ws.on('message', function incoming(data) {
    const message = data.toString();
    console.log('Received:', message);

    if (message.includes('file_added')) {
        console.log('✅ Received file_added event!');
        process.exit(0);
    }
});

ws.on('error', function error(err) {
    console.error('WebSocket error:', err);
    process.exit(1);
});

// Timeout after 10 seconds
setTimeout(() => {
    console.error('❌ Timeout waiting for event');
    process.exit(1);
}, 10000);
