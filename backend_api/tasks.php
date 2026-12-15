<?php
require __DIR__.'/config.php';
function respond(int $status, array $data): void {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}
function fail(int $status, string $message): void { respond($status,['success'=>false,'message'=>$message]); }
function payload(): array {
    $data = json_decode(file_get_contents('php://input'), true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) fail(400,'JSON tidak valid');
    return $data;
}
function fields(array $data, bool $create): array {
    $result = [];
    if ($create || array_key_exists('title',$data)) {
        $title = $data['title'] ?? '';
        if (!is_string($title) || trim($title)==='' || mb_strlen(trim($title),'UTF-8')>255) fail(422,'Judul wajib diisi, maksimal 255 karakter');
        $result['title'] = trim($title);
    }
    if ($create || array_key_exists('note',$data)) {
        $note = $data['note'] ?? '';
        if (!is_string($note) || mb_strlen($note,'UTF-8')>4000) fail(422,'Catatan maksimal 4000 karakter');
        $result['note'] = trim($note);
    }
    if ($create || array_key_exists('priority',$data)) {
        $priority = $data['priority'] ?? 'Medium';
        if (!in_array($priority,['Low','Medium','High'],true)) fail(422,'Priority tidak valid');
        $result['priority'] = $priority;
    }
    if ($create || array_key_exists('deadline',$data)) {
        $date = $data['deadline'] ?? null;
        if ($date !== null && (!is_string($date) || !preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/D',$date) || !checkdate((int)substr($date,5,2),(int)substr($date,8,2),(int)substr($date,0,4)) || (int)substr($date,0,4)<1000)) fail(422,'Deadline tidak valid (YYYY-MM-DD)');
        $result['deadline'] = $date;
    }
    if ($create || array_key_exists('done',$data)) {
        $done = $data['done'] ?? false;
        if (!in_array($done,[true,false,0,1,'0','1'],true)) fail(422,'Status done tidak valid');
        $result['done'] = (int)$done;
    }
    return $result;
}
function taskId(): int {
    $id = filter_var($_GET['id'] ?? null,FILTER_VALIDATE_INT,['options'=>['min_range'=>1]]);
    if ($id===false) fail(400,'ID tidak valid');
    return $id;
}
try {
    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            $rows = $pdo->query('SELECT id,title,note,priority,deadline,done FROM tasks ORDER BY id DESC')->fetchAll();
            respond(200,['success'=>true,'data'=>$rows]);
            break;
        case 'POST':
            $data = fields(payload(),true);
            $stmt = $pdo->prepare('INSERT INTO tasks (title,note,priority,deadline,done) VALUES (:title,:note,:priority,:deadline,:done)');
            $stmt->execute($data);
            respond(201,['success'=>true,'id'=>(int)$pdo->lastInsertId()]);
            break;
        case 'PATCH':
            $id = taskId();
            $data = fields(payload(),false);
            if (!$data) fail(422,'Tidak ada field yang diperbarui');
            $check = $pdo->prepare('SELECT id FROM tasks WHERE id=?'); $check->execute([$id]);
            if (!$check->fetch()) fail(404,'Task tidak ditemukan');
            $set = implode(', ',array_map(function($key){ return "$key=:$key"; },array_keys($data)));
            $data['id'] = $id;
            $pdo->prepare("UPDATE tasks SET $set WHERE id=:id")->execute($data);
            respond(200,['success'=>true]);
            break;
        case 'DELETE':
            $stmt=$pdo->prepare('DELETE FROM tasks WHERE id=?'); $stmt->execute([taskId()]);
            if (!$stmt->rowCount()) fail(404,'Task tidak ditemukan');
            respond(200,['success'=>true]);
            break;
        default: header('Allow: GET, POST, PATCH, DELETE, OPTIONS'); fail(405,'Method tidak didukung');
    }
} catch (Throwable $e) {
    error_log('SmartTask API: '.$e->getMessage());
    fail(500,'Terjadi kesalahan server');
}
