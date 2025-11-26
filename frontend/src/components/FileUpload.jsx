import { useCallback, useState } from 'react';
import { useDropzone } from 'react-dropzone';
import axios from 'axios';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Progress } from '@/components/ui/progress';
import { toast } from 'sonner';
import { UploadCloud } from 'lucide-react';

export const FileUpload = () => {
    const [uploading, setUploading] = useState(false);
    const [progress, setProgress] = useState(0);

    const onDrop = useCallback(async (acceptedFiles) => {
        if (acceptedFiles.length === 0) return;

        setUploading(true);
        setProgress(0);

        // Upload files sequentially or parallel. Let's do sequential for simplicity with progress.
        for (const file of acceptedFiles) {
            const formData = new FormData();
            formData.append('file', file);

            try {
                await axios.post('/api/upload', formData, {
                    headers: {
                        'Content-Type': 'multipart/form-data',
                    },
                    onUploadProgress: (progressEvent) => {
                        const percentCompleted = Math.round(
                            (progressEvent.loaded * 100) / (progressEvent.total || 1)
                        );
                        setProgress(percentCompleted);
                    },
                });
                toast.success(`Uploaded ${file.name}`);
            } catch (error) {
                console.error(error);
                toast.error(`Failed to upload ${file.name}`);
            }
        }

        setUploading(false);
        setProgress(0);
        // Note: react-dropzone doesn't expose a clear method directly easily without a ref or controlled input.
        // But since we are just processing 'acceptedFiles' which is an event argument, we don't need to clear it.
        // However, the visual preview (if we had one) would need clearing.
        // Since we don't show a preview list, just the dropzone, we are good.
        // But let's add a small delay before resetting progress to 0 for better UX.
        setTimeout(() => setProgress(0), 1000);
    }, []);

    const { getRootProps, getInputProps, isDragActive } = useDropzone({ onDrop });

    return (
        <Card className="w-full">
            <CardHeader>
                <CardTitle>Upload Files</CardTitle>
            </CardHeader>
            <CardContent>
                <div
                    {...getRootProps()}
                    className={`border-2 border-dashed rounded-lg p-10 text-center cursor-pointer transition-colors ${isDragActive ? 'border-primary bg-primary/10' : 'border-muted-foreground/25'
                        }`}
                >
                    <input {...getInputProps()} />
                    <div className="flex flex-col items-center gap-2">
                        <UploadCloud className="h-10 w-10 text-muted-foreground" />
                        {isDragActive ? (
                            <p>Drop the files here ...</p>
                        ) : (
                            <p>Drag & drop files here, or click to select files</p>
                        )}
                    </div>
                </div>
                {uploading && (
                    <div className="mt-4 space-y-2">
                        <Progress value={progress} />
                        <p className="text-sm text-muted-foreground text-center">Uploading...</p>
                    </div>
                )}
            </CardContent>
        </Card>
    );
};
