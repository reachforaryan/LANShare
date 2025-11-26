import { FileUpload } from '@/components/FileUpload';
import { FileList } from '@/components/FileList';
import { Toaster } from '@/components/ui/sonner';

function App() {
    return (
        <div className="min-h-screen bg-background p-8">
            <div className="max-w-4xl mx-auto space-y-8">
                <header className="text-center space-y-2">
                    <h1 className="text-4xl font-bold tracking-tight">LANShare</h1>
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
