import { useEffect, useRef, useState } from 'react';

export const useWebSocket = (url) => {
    const [lastMessage, setLastMessage] = useState(null);
    const [isConnected, setIsConnected] = useState(false);
    const ws = useRef(null);

    useEffect(() => {
        const connect = () => {
            const socket = new WebSocket(url);
            ws.current = socket;

            socket.onopen = () => {
                console.log('WebSocket connected');
                setIsConnected(true);
            };

            socket.onmessage = (event) => {
                setLastMessage(event.data);
            };

            socket.onclose = () => {
                console.log('WebSocket disconnected, retrying...');
                setIsConnected(false);
                setTimeout(connect, 3000);
            };

            socket.onerror = (error) => {
                console.error('WebSocket error:', error);
                socket.close();
            };
        };

        connect();

        return () => {
            if (ws.current) {
                ws.current.close();
            }
        };
    }, [url]);

    return { lastMessage, isConnected };
};
