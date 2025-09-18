-- Create the main students table
CREATE TABLE students (
    id VARCHAR(50) PRIMARY KEY,
    student_number VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    date_of_birth DATE,
    grade VARCHAR(10),
    major VARCHAR(100),
    enrollment_date DATE,
    street VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(10),
    country VARCHAR(100) DEFAULT 'USA',
    emergency_contact_name VARCHAR(100),
    emergency_relationship VARCHAR(50),
    emergency_phone VARCHAR(20),
    status ENUM('Active', 'Inactive', 'Graduated') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX idx_students_status ON students(status);
CREATE INDEX idx_students_grade ON students(grade);
CREATE INDEX idx_students_major ON students(major);
CREATE INDEX idx_students_enrollment_date ON students(enrollment_date);
CREATE INDEX idx_students_name ON students(first_name, last_name);
CREATE INDEX idx_students_email ON students(email);

-- Insert sample data
INSERT INTO students (
    id, student_number, first_name, last_name, email, phone, 
    date_of_birth, grade, major, enrollment_date,
    street, city, state, zip_code, country,
    emergency_contact_name, emergency_relationship, emergency_phone,
    status
) VALUES 
('1', 'STU001', 'John', 'Doe', 'john.doe@email.com', '+1-555-0123',
 '2000-05-15', '12', 'Computer Science', '2023-09-01',
 '123 Main St', 'New York', 'NY', '10001', 'USA',
 'Jane Doe', 'Mother', '+1-555-0124', 'Active'),
('2', 'STU002', 'Alice', 'Smith', 'alice.smith@email.com', '+1-555-0125',
 '1999-12-03', '12', 'Mathematics', '2023-09-01',
 '456 Oak Ave', 'Los Angeles', 'CA', '90210', 'USA',
 'Bob Smith', 'Father', '+1-555-0126', 'Active');

-- Common SQL Queries
SELECT * FROM students WHERE status = 'Active';
SELECT * FROM students WHERE grade = '12';
SELECT * FROM students WHERE major LIKE '%Computer%';
SELECT status, COUNT(*) FROM students GROUP BY status;
export interface Student {
  id: string;
  studentNumber: string;
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  dateOfBirth: string;
  grade: string;
  major: string;
  enrollmentDate: string;
  address: {
    street: string;
    city: string;
    state: string;
    zipCode: string;
    country: string;
  };
  emergencyContact: {
    name: string;
    relationship: string;
    phone: string;
  };
  status: 'Active' | 'Inactive' | 'Graduated';
  createdAt: string;
  updatedAt: string;
}

export type StudentFormData = Omit<Student, 'id' | 'createdAt' | 'updatedAt'>;

export interface QueryResult {
  data: Student[];
  query: string;
  executionTime: number;
  rowCount: number;
}
import { Student, StudentFormData } from '@/types/student';

const STORAGE_KEY = 'students_db';

export class StudentDatabase {
  private static instance: StudentDatabase;
  
  private constructor() {
    this.initializeDatabase();
  }
  
  public static getInstance(): StudentDatabase {
    if (!StudentDatabase.instance) {
      StudentDatabase.instance = new StudentDatabase();
    }
    return StudentDatabase.instance;
  }
  
  private initializeDatabase(): void {
    const existing = localStorage.getItem(STORAGE_KEY);
    if (!existing) {
      const sampleStudents: Student[] = [
        {
          id: '1',
          studentNumber: 'STU001',
          firstName: 'John',
          lastName: 'Doe',
          email: 'john.doe@email.com',
          phone: '+1-555-0123',
          dateOfBirth: '2000-05-15',
          grade: '12',
          major: 'Computer Science',
          enrollmentDate: '2023-09-01',
          address: {
            street: '123 Main St',
            city: 'New York',
            state: 'NY',
            zipCode: '10001',
            country: 'USA'
          },
          emergencyContact: {
            name: 'Jane Doe',
            relationship: 'Mother',
            phone: '+1-555-0124'
          },
          status: 'Active',
          createdAt: '2023-09-01T10:00:00Z',
          updatedAt: '2023-09-01T10:00:00Z'
        }
      ];
      localStorage.setItem(STORAGE_KEY, JSON.stringify(sampleStudents));
    }
  }
  
  public getAllStudents(): Student[] {
    const data = localStorage.getItem(STORAGE_KEY);
    return data ? JSON.parse(data) : [];
  }
  
  public getStudentById(id: string): Student | undefined {
    const students = this.getAllStudents();
    return students.find(student => student.id === id);
  }
  
  public addStudent(studentData: StudentFormData): Student {
    const students = this.getAllStudents();
    const newStudent: Student = {
      ...studentData,
      id: this.generateId(),
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
    
    students.push(newStudent);
    localStorage.setItem(STORAGE_KEY, JSON.stringify(students));
    return newStudent;
  }
  
  public updateStudent(id: string, studentData: Partial<StudentFormData>): Student | null {
    const students = this.getAllStudents();
    const index = students.findIndex(student => student.id === id);
    
    if (index === -1) return null;
    
    students[index] = {
      ...students[index],
      ...studentData,
      updatedAt: new Date().toISOString()
    };
    
    localStorage.setItem(STORAGE_KEY, JSON.stringify(students));
    return students[index];
  }
  
  public deleteStudent(id: string): boolean {
    const students = this.getAllStudents();
    const filteredStudents = students.filter(student => student.id !== id);
    
    if (filteredStudents.length === students.length) return false;
    
    localStorage.setItem(STORAGE_KEY, JSON.stringify(filteredStudents));
    return true;
  }
  
  public searchStudents(query: string): Student[] {
    const students = this.getAllStudents();
    const lowercaseQuery = query.toLowerCase();
    
    return students.filter(student =>
      student.firstName.toLowerCase().includes(lowercaseQuery) ||
      student.lastName.toLowerCase().includes(lowercaseQuery) ||
      student.email.toLowerCase().includes(lowercaseQuery) ||
      student.studentNumber.toLowerCase().includes(lowercaseQuery) ||
      student.major.toLowerCase().includes(lowercaseQuery)
    );
  }
  
  private generateId(): string {
    return Date.now().toString() + Math.random().toString(36).substr(2, 9);
  }
  
  public exportToCSV(): string {
    const students = this.getAllStudents();
    const headers = [
      'ID', 'Student Number', 'First Name', 'Last Name', 'Email', 'Phone',
      'Date of Birth', 'Grade', 'Major', 'Enrollment Date', 'Street', 'City',
      'State', 'ZIP Code', 'Country', 'Emergency Contact Name', 'Emergency Relationship',
      'Emergency Phone', 'Status', 'Created At', 'Updated At'
    ];
    
    const csvContent = [
      headers.join(','),
      ...students.map(student => [
        student.id,
        student.studentNumber,
        student.firstName,
        student.lastName,
        student.email,
        student.phone,
        student.dateOfBirth,
        student.grade,
        student.major,
        student.enrollmentDate,
        student.address.street,
        student.address.city,
        student.address.state,
        student.address.zipCode,
        student.address.country,
        student.emergencyContact.name,
        student.emergencyContact.relationship,
        student.emergencyContact.phone,
        student.status,
        student.createdAt,
        student.updatedAt
      ].map(field => `"${field}"`).join(','))
    ].join('\n');
    
    return csvContent;
  }
}

export const db = StudentDatabase.getInstance();
import { useState, useEffect } from 'react';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Badge } from '@/components/ui/badge';
import StudentForm from '@/components/StudentForm';
import StudentList from '@/components/StudentList';
import StudentProfile from '@/components/StudentProfile';
import SQLQuery from '@/components/SQLQuery';
import { Student } from '@/types/student';
import { db } from '@/lib/database';
import { Users, UserPlus, Database, BarChart3, GraduationCap } from 'lucide-react';

type ViewMode = 'dashboard' | 'add' | 'edit' | 'view' | 'sql';

export default function Index() {
  const [students, setStudents] = useState<Student[]>([]);
  const [currentView, setCurrentView] = useState<ViewMode>('dashboard');
  const [selectedStudent, setSelectedStudent] = useState<Student | null>(null);
  const [activeTab, setActiveTab] = useState('overview');

  useEffect(() => {
    refreshStudents();
  }, []);

  const refreshStudents = () => {
    setStudents(db.getAllStudents());
  };

  const handleAddStudent = () => {
    setSelectedStudent(null);
    setCurrentView('add');
  };

  const handleEditStudent = (student: Student) => {
    setSelectedStudent(student);
    setCurrentView('edit');
  };

  const handleViewStudent = (student: Student) => {
    setSelectedStudent(student);
    setCurrentView('view');
  };

  const handleSaveStudent = () => {
    refreshStudents();
    setCurrentView('dashboard');
    setSelectedStudent(null);
  };

  const handleCancel = () => {
    setCurrentView('dashboard');
    setSelectedStudent(null);
  };

  const getStats = () => {
    const total = students.length;
    const active = students.filter(s => s.status === 'Active').length;
    const graduated = students.filter(s => s.status === 'Graduated').length;
    const inactive = students.filter(s => s.status === 'Inactive').length;
    
    return { total, active, graduated, inactive };
  };

  const stats = getStats();

  if (currentView === 'add' || currentView === 'edit') {
    return (
      <div className="min-h-screen bg-gray-50 p-6">
        <StudentForm
          student={selectedStudent || undefined}
          onSave={handleSaveStudent}
          onCancel={handleCancel}
        />
      </div>
    );
  }

  if (currentView === 'view' && selectedStudent) {
    return (
      <div className="min-h-screen bg-gray-50 p-6">
        <StudentProfile
          student={selectedStudent}
          onBack={handleCancel}
          onEdit={() => handleEditStudent(selectedStudent)}
        />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <div className="bg-white shadow-sm border-b">
        <div className="max-w-7xl mx-auto px-6 py-4">
          <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
            <div>
              <h1 className="text-2xl font-bold text-gray-900 flex items-center">
                <GraduationCap className="w-8 h-8 mr-3 text-blue-600" />
                Student Management System
              </h1>
              <p className="text-gray-600 mt-1">Manage student records with SQL-like functionality</p>
            </div>
            <Button onClick={handleAddStudent} className="w-full sm:w-auto">
              <UserPlus className="w-4 h-4 mr-2" />
              Add New Student
            </Button>
          </div>
        </div>
      </div>

      {/* Main Content */}
      <div className="max-w-7xl mx-auto px-6 py-6">
        <Tabs value={activeTab} onValueChange={setActiveTab} className="space-y-6">
          <TabsList className="grid w-full grid-cols-3">
            <TabsTrigger value="overview">Overview</TabsTrigger>
            <TabsTrigger value="students">Students</TabsTrigger>
            <TabsTrigger value="sql">SQL Query</TabsTrigger>
          </TabsList>

          <TabsContent value="overview" className="space-y-6">
            {/* Statistics Cards */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
              <Card>
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium">Total Students</CardTitle>
                  <Users className="h-4 w-4 text-muted-foreground" />
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold">{stats.total}</div>
                  <p className="text-xs text-muted-foreground">All registered students</p>
                </CardContent>
              </Card>

              <Card>
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium">Active Students</CardTitle>
                  <BarChart3 className="h-4 w-4 text-muted-foreground" />
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold text-green-600">{stats.active}</div>
                  <p className="text-xs text-muted-foreground">Currently enrolled</p>
                </CardContent>
              </Card>

              <Card>
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium">Graduated</CardTitle>
                  <GraduationCap className="h-4 w-4 text-muted-foreground" />
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold text-blue-600">{stats.graduated}</div>
                  <p className="text-xs text-muted-foreground">Completed studies</p>
                </CardContent>
              </Card>

              <Card>
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium">Inactive</CardTitle>
                  <Database className="h-4 w-4 text-muted-foreground" />
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold text-gray-600">{stats.inactive}</div>
                  <p className="text-xs text-muted-foreground">Not currently enrolled</p>
                </CardContent>
              </Card>
            </div>
          </TabsContent>

          <TabsContent value="students">
            <StudentList
              students={students}
              onEdit={handleEditStudent}
              onView={handleViewStudent}
              onRefresh={refreshStudents}
            />
          </TabsContent>

          <TabsContent value="sql">
            <SQLQuery />
          </TabsContent>
        </Tabs>
      </div>
    </div>
  );
}
mport { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Separator } from '@/components/ui/separator';
import { Student, StudentFormData } from '@/types/student';
import { db } from '@/lib/database';
import { toast } from 'sonner';

interface StudentFormProps {
  student?: Student;
  onSave: () => void;
  onCancel: () => void;
}

export default function StudentForm({ student, onSave, onCancel }: StudentFormProps) {
  const [formData, setFormData] = useState<StudentFormData>({
    studentNumber: student?.studentNumber || '',
    firstName: student?.firstName || '',
    lastName: student?.lastName || '',
    email: student?.email || '',
    phone: student?.phone || '',
    dateOfBirth: student?.dateOfBirth || '',
    grade: student?.grade || '',
    major: student?.major || '',
    enrollmentDate: student?.enrollmentDate || new Date().toISOString().split('T')[0],
    address: {
      street: student?.address.street || '',
      city: student?.address.city || '',
      state: student?.address.state || '',
      zipCode: student?.address.zipCode || '',
      country: student?.address.country || 'USA'
    },
    emergencyContact: {
      name: student?.emergencyContact.name || '',
      relationship: student?.emergencyContact.relationship || '',
      phone: student?.emergencyContact.phone || ''
    },
    status: student?.status || 'Active'
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    try {
      if (student) {
        db.updateStudent(student.id, formData);
        toast.success('Student updated successfully!');
      } else {
        db.addStudent(formData);
        toast.success('Student added successfully!');
      }
      onSave();
    } catch (error) {
      toast.error('Error saving student data');
    }
  };

  const updateFormData = (field: string, value: string) => {
    if (field.includes('.')) {
      const [parent, child] = field.split('.');
      setFormData(prev => ({
        ...prev,
        [parent]: {
          ...(prev[parent as keyof StudentFormData] as Record<string, unknown>),
          [child]: value
        }
      }));
    } else {
      setFormData(prev => ({ ...prev, [field]: value }));
    }
  };

  return (
    <Card className="max-w-4xl mx-auto">
      <CardHeader>
        <CardTitle>{student ? 'Edit Student' : 'Add New Student'}</CardTitle>
      </CardHeader>
      <CardContent>
        <form onSubmit={handleSubmit} className="space-y-6">
          {/* Personal Information */}
          <div>
            <h3 className="text-lg font-semibold mb-4">Personal Information</h3>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <Label htmlFor="studentNumber">Student Number *</Label>
                <Input
                  id="studentNumber"
                  value={formData.studentNumber}
                  onChange={(e) => updateFormData('studentNumber', e.target.value)}
                  required
                />
              </div>
              <div>
                <Label htmlFor="firstName">First Name *</Label>
                <Input
                  id="firstName"
                  value={formData.firstName}
                  onChange={(e) => updateFormData('firstName', e.target.value)}
                  required
                />
              </div>
              <div>
                <Label htmlFor="lastName">Last Name *</Label>
                <Input
                  id="lastName"
                  value={formData.lastName}
                  onChange={(e) => updateFormData('lastName', e.target.value)}
                  required
                />
              </div>
              <div>
                <Label htmlFor="email">Email *</Label>
                <Input
                  id="email"
                  type="email"
                  value={formData.email}
                  onChange={(e) => updateFormData('email', e.target.value)}
                  required
                />
              </div>
            </div>
          </div>

          <Separator />

          {/* Academic Information */}
          <div>
            <h3 className="text-lg font-semibold mb-4">Academic Information</h3>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <Label htmlFor="grade">Grade/Class</Label>
                <Input
                  id="grade"
                  value={formData.grade}
                  onChange={(e) => updateFormData('grade', e.target.value)}
                />
              </div>
              <div>
                <Label htmlFor="major">Major/Subject</Label>
                <Input
                  id="major"
                  value={formData.major}
                  onChange={(e) => updateFormData('major', e.target.value)}
                />
              </div>
            </div>
          </div>

          {/* Form Actions */}
          <div className="flex gap-4 pt-6">
            <Button type="submit" className="flex-1">
              {student ? 'Update Student' : 'Add Student'}
            </Button>
            <Button type="button" variant="outline" onClick={onCancel} className="flex-1">
              Cancel
            </Button>
          </div>
        </form>
      </CardContent>
    </Card>
  );
}
import { useState, useMemo } from 'react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Student } from '@/types/student';
import { db } from '@/lib/database';
import { toast } from 'sonner';
import { Search, Edit, Trash2, Eye, Download } from 'lucide-react';

interface StudentListProps {
  students: Student[];
  onEdit: (student: Student) => void;
  onView: (student: Student) => void;
  onRefresh: () => void;
}

export default function StudentList({ students, onEdit, onView, onRefresh }: StudentListProps) {
  const [searchTerm, setSearchTerm] = useState('');

  const filteredStudents = useMemo(() => {
    return students.filter(student => 
      student.firstName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      student.lastName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      student.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
      student.studentNumber.toLowerCase().includes(searchTerm.toLowerCase())
    );
  }, [students, searchTerm]);

  const handleDelete = (student: Student) => {
    if (window.confirm(`Delete ${student.firstName} ${student.lastName}?`)) {
      try {
        db.deleteStudent(student.id);
        toast.success('Student deleted successfully!');
        onRefresh();
      } catch (error) {
        toast.error('Error deleting student');
      }
    }
  };

  const handleExport = () => {
    try {
      const csvContent = db.exportToCSV();
      const blob = new Blob([csvContent], { type: 'text/csv' });
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `students_export_${new Date().toISOString().split('T')[0]}.csv`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      window.URL.revokeObjectURL(url);
      toast.success('Student data exported successfully!');
    } catch (error) {
      toast.error('Error exporting data');
    }
  };

  return (
    <Card>
      <CardHeader>
        <div className="flex justify-between items-center">
          <CardTitle>Students ({filteredStudents.length})</CardTitle>
          <Button onClick={handleExport} variant="outline" size="sm">
            <Download className="w-4 h-4 mr-2" />
            Export CSV
          </Button>
        </div>
        
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-4 h-4" />
          <Input
            placeholder="Search students..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
      </CardHeader>
      <CardContent>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Student #</TableHead>
              <TableHead>Name</TableHead>
              <TableHead>Email</TableHead>
              <TableHead>Grade</TableHead>
              <TableHead>Status</TableHead>
              <TableHead>Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filteredStudents.map((student) => (
              <TableRow key={student.id}>
                <TableCell className="font-medium">{student.studentNumber}</TableCell>
                <TableCell>{student.firstName} {student.lastName}</TableCell>
                <TableCell>{student.email}</TableCell>
                <TableCell>{student.grade}</TableCell>
                <TableCell>
                  <Badge variant={student.status === 'Active' ? 'default' : 'secondary'}>
                    {student.status}
                  </Badge>
                </TableCell>
                <TableCell>
                  <div className="flex gap-2">
                    <Button variant="ghost" size="sm" onClick={() => onView(student)}>
                      <Eye className="w-4 h-4" />
                    </Button>
                    <Button variant="ghost" size="sm" onClick={() => onEdit(student)}>
                      <Edit className="w-4 h-4" />
                    </Button>
                    <Button variant="ghost" size="sm" onClick={() => handleDelete(student)}>
                      <Trash2 className="w-4 h-4" />
                    </Button>
                  </div>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </CardContent>
    </Card>
  );
}
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Textarea } from '@/components/ui/textarea';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { Badge } from '@/components/ui/badge';
import { SQLParser, QueryResult } from '@/lib/sqlParser';
import { Play, Database } from 'lucide-react';

export default function SQLQuery() {
  const [query, setQuery] = useState('SELECT * FROM students');
  const [result, setResult] = useState<QueryResult | null>(null);
  const [isExecuting, setIsExecuting] = useState(false);

  const handleExecuteQuery = async () => {
    if (!query.trim()) return;
    
    setIsExecuting(true);
    try {
      await new Promise(resolve => setTimeout(resolve, 300));
      const queryResult = SQLParser.executeQuery(query);
      setResult(queryResult);
    } catch (error) {
      setResult({
        data: [],
        query,
        executionTime: 0,
        rowCount: 0,
        error: error instanceof Error ? error.message : 'Unknown error'
      });
    } finally {
      setIsExecuting(false);
    }
  };

  const sampleQueries = [
    "SELECT * FROM students",
    "SELECT * FROM students WHERE status = 'Active'",
    "SELECT * FROM students WHERE grade = '12'",
    "SELECT * FROM students WHERE major LIKE '%Computer%'"
  ];

  return (
    <div className="space-y-6">
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center">
            <Database className="w-5 h-5 mr-2" />
            SQL Query Interface
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div>
            <Textarea
              placeholder="Enter your SQL query here..."
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              className="min-h-[120px] font-mono"
            />
          </div>
          <Button 
            onClick={handleExecuteQuery} 
            disabled={isExecuting || !query.trim()}
          >
            <Play className="w-4 h-4 mr-2" />
            {isExecuting ? 'Executing...' : 'Execute Query'}
          </Button>
          
          <div className="space-y-2">
            <h4 className="font-semibold">Sample Queries:</h4>
            {sampleQueries.map((sampleQuery, index) => (
              <Button
                key={index}
                variant="outline"
                size="sm"
                onClick={() => setQuery(sampleQuery)}
                className="font-mono text-sm"
              >
                {sampleQuery}
              </Button>
            ))}
          </div>
        </CardContent>
      </Card>

      {result && (
        <Card>
          <CardHeader>
            <div className="flex justify-between items-center">
              <CardTitle>Query Results</CardTitle>
              <div className="flex gap-2">
                <Badge variant="outline">{result.executionTime.toFixed(2)}ms</Badge>
                <Badge variant="outline">{result.rowCount} rows</Badge>
              </div>
            </div>
          </CardHeader>
          <CardContent>
            {result.error ? (
              <div className="p-4 bg-red-50 border border-red-200 rounded-lg">
                <p className="text-red-800 font-semibold">Error:</p>
                <p className="text-red-700">{result.error}</p>
              </div>
            ) : result.data.length === 0 ? (
              <p className="text-gray-600">No results found.</p>
            ) : (
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Student #</TableHead>
                    <TableHead>Name</TableHead>
                    <TableHead>Email</TableHead>
                    <TableHead>Grade</TableHead>
                    <TableHead>Status</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {result.data.map((student) => (
                    <TableRow key={student.id}>
                      <TableCell>{student.studentNumber}</TableCell>
                      <TableCell>{student.firstName} {student.lastName}</TableCell>
                      <TableCell>{student.email}</TableCell>
                      <TableCell>{student.grade}</TableCell>
                      <TableCell>
                        <Badge variant={student.status === 'Active' ? 'default' : 'secondary'}>
                          {student.status}
                        </Badge>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>
      )}
    </div>
  );
}
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <link rel="icon" href="https://public-frontend-cos.metadl.com/mgx/img/favicon.png" type="image/png">
  <title>Student Management System</title>
  <meta name="description" content="Modern web-based student management system with SQL functionality" />
</head>
<body>
  <div id="root"></div>
  <script type="module" src="/src/main.tsx"></script>
</body>
</html>
{
  "name": "student-management-system",
  "private": true,
  "version": "0.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "lint": "eslint . --ext ts,tsx --report-unused-disable-directives --max-warnings 0",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.8.1",
    "@tanstack/react-query": "^4.28.0",
    "lucide-react": "^0.263.1",
    "sonner": "^1.0.3"
  },
  "devDependencies": {
    "@types/react": "^18.2.15",
    "@types/react-dom": "^18.2.7",
    "@typescript-eslint/eslint-plugin": "^6.0.0",
    "@typescript-eslint/parser": "^6.0.0",
    "@vitejs/plugin-react": "^4.0.3",
    "autoprefixer": "^10.4.14",
    "eslint": "^8.45.0",
    "eslint-plugin-react-hooks": "^4.6.0",
    "eslint-plugin-react-refresh": "^0.4.3",
    "postcss": "^8.4.24",
    "tailwindcss": "^3.3.0",
    "typescript": "^5.0.2",
    "vite": "^4.4.5"
  }
}