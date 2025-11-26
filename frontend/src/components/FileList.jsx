import { useEffect, useState } from 'react';
import axios from 'axios';
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from '@/components/ui/table';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Download, File } from 'lucide-react';
import { useWebSocket } from '@/hooks/useWebSocket';

export const FileList = () => {
    const [files, setFiles] = useState([]);
    // Use relative URL for WS to work with proxy or same host
    const { lastMessage } = useWebSocket(`ws://${window.location.hostname}:8080/ws`);

    const fetchFiles = async () => {
        try {
            const response = await axios.get('/api/files');
            if (Array.isArray(response.data)) {
                setFiles(response.data);
            } else {
                console.error('API returned non-array:', response.data);
                setFiles([]);
            }
        } catch (error) {
            console.error('Failed to fetch files', error);
        }
    };

    useEffect(() => {
        fetchFiles();
    }, []);

    useEffect(() => {
        if (lastMessage === 'file_added') {
            fetchFiles();
        }
    }, [lastMessage]);

    const formatSize = (bytes) => {
        if (bytes === 0) return '0 B';
        const k = 1024;
        const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    };

    const handleDownload = (filename) => {
        window.location.href = `/api/files/${filename}`;
    };

    return (
        <Card className="w-full">
            <CardHeader>
                <CardTitle>Shared Files</CardTitle>
            </CardHeader>
            <CardContent>
                <Table>
                    <TableHeader>
                        <TableRow>
                            <TableHead>Name</TableHead>
                            <TableHead>Size</TableHead>
                            <TableHead className="text-right">Action</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {files.length === 0 ? (
                            <TableRow>
                                <TableCell colSpan={3} className="text-center py-10 text-muted-foreground">
                                    <div className="flex flex-col items-center gap-2">
                                        <File className="h-8 w-8 opacity-50" />
                                        <p>No files shared yet.</p>
                                        <p className="text-xs">Upload a file to get started.</p>
                                    </div>
                                </TableCell>
                            </TableRow>
                        ) : (
                            files.map((file) => (
                                <TableRow key={file.filename}>
                                    <TableCell className="font-medium flex items-center gap-2">
                                        <File className="h-4 w-4" />
                                        {file.filename}
                                    </TableCell>
                                    <TableCell>{formatSize(file.size)}</TableCell>
                                    <TableCell className="text-right">
                                        <Button
                                            variant="ghost"
                                            size="icon"
                                            onClick={() => handleDownload(file.filename)}
                                        >
                                            <Download className="h-4 w-4" />
                                        </Button>
                                    </TableCell>
                                </TableRow>
                            ))
                        )}
                    </TableBody>
                </Table>
            </CardContent>
        </Card>
    );
};