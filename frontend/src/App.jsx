import { FileUpload } from '@/components/FileUpload';
import { FileList } from '@/components/FileList';
import { Toaster } from '@/components/ui/sonner';
import { useWebSocket } from '@/hooks/useWebSocket';
import { Wifi, WifiOff } from 'lucide-react';

function App() {
    // Use relative URL for WS to work with proxy or same host
    const { isConnected } = useWebSocket(`ws://${window.location.hostname}:8080/ws`);

    return (
        <div className="min-h-screen bg-background p-4 md:p-8">
            <div className="max-w-4xl mx-auto space-y-8">
                <header className="text-center space-y-2 relative">
                    <div className="absolute right-0 top-0">
                        {isConnected ? (
                            <div className="flex items-center gap-1 text-green-500 text-sm font-medium">
                                <Wifi className="h-4 w-4" />
                                <span className="hidden sm:inline">Online</span>
                            </div>
                        ) : (
                            <div className="flex items-center gap-1 text-red-500 text-sm font-medium">
                                <WifiOff className="h-4 w-4" />
                                <span className="hidden sm:inline">Offline</span>
                            </div>
                        )}
                    </div>
                    <h1 className="text-3xl md:text-4xl font-bold tracking-tight">LANShare</h1>
                    <p className="text-muted-foreground">
                        Simple, fast local file sharing.
                    </p>
                </header>

                <div className="grid gap-8 md:grid-cols-2">
                    <div className="space-y-8">
                        <FileUpload />
                    </div>
                    <div className="space-y-8">
                        <FileList />
                    </div>
                </div>
            </div>
            <Toaster />
        </div>
    );
}

export default App;
