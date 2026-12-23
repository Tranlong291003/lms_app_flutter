const http = require('node:http');
const roles = ['user', 'mentor', 'admin'];
const profiles = Object.fromEntries(roles.map(role => [role, {
  uid: 'qa-' + role, name: 'MindBridge ' + role, role,
  email: role + '@mindbridge.invalid', is_active: true,
}]));
const category = { category_id: 1, name: 'Lập trình QA', description: 'Dữ liệu kiểm thử' };
const course = { course_id: 253, title: 'Flutter QA đa nền tảng', description: 'Khoá học kiểm thử nội bộ.',
  instructor_uid: 'qa-mentor', instructor_name: profiles.mentor.name, category_id: 1, category_name: category.name,
  price: 899000, discount_price: 599000, status: 'approved', level: 'Cơ bản', lesson_count: 1, total_duration: '00:10:00' };
const reply = (res, data, code = 200) => {res.writeHead(code, {'content-type':'application/json; charset=utf-8'}); res.end(JSON.stringify(data));};
const is = (p, re) => re.test(p);
http.createServer(async (req, res) => {
  const p = new URL(req.url, 'http://127.0.0.1').pathname;
  const token = (req.headers.authorization || '').replace('Bearer qa-fixture-', '');
  const role = roles.includes(token) ? token : null;
  const user = profiles[role];
  console.log(req.method, p, role || 'guest');
  if (p === '/health') return reply(res, { ok: true });
  if (p === '/api/auth/login' && req.method === 'POST') {
    const chunks = []; for await (const c of req) chunks.push(c);
    const input = JSON.parse(Buffer.concat(chunks));
    const selected = roles.find(r => input.email === profiles[r].email);
    if (!selected || input.password !== 'FixturePassword1!') return reply(res,{error:'Thông tin đăng nhập không đúng'},401);
    return reply(res, {access_token:'qa-fixture-'+selected,refresh_token:'qa-refresh-'+selected,user:profiles[selected]});
  }
  if (p === '/api/auth/logout') return reply(res,{success:true});
  if (p === '/api/auth/me') return user ? reply(res,{user}) : reply(res,{error:'Phiên không hợp lệ'},401);
  if (p === '/api/app-stats') return reply(res,{role,total_courses:1,total_students:1,total_lessons:1,avg_rating:4.5,total_users:3,total_quizzes:0,total_reviews:0});
  if (p.startsWith('/api/notifications')) return reply(res,{notifications:[]});
  if (req.method !== 'GET') return reply(res,{error:'Thao tác này chưa có trong fixture'},405);
  if (p === '/api/users/listmentor') return reply(res,{mentors:[profiles.mentor]});
  if (p === '/api/users') return reply(res,{users:Object.values(profiles),total:3});
  if (p.startsWith('/api/users/checkactive/')) return reply(res,{is_active:true});
  if (p.startsWith('/api/users/')) return reply(res,{user:profiles[p.split('/').pop().replace(/^qa-/,'')] || user || profiles.user});
  if (p === '/api/courses/253') return reply(res,{data:course});
  if (p.startsWith('/api/courses/mentor/')) return reply(res,{data:{approved:[course],pending:[],rejected:[]},total:1});
  if (p === '/api/courses') return reply(res,{data:{approved:[course],pending:[],rejected:[]},total:1});
  if (p === '/api/course-categories') return reply(res,{data:[category]});
  if (p.startsWith('/api/enrollments/check/')) return reply(res,{data:{enrolled:false},enrolled:false});
  if (p.startsWith('/api/enrollments/progress')) return reply(res,{data:{completed_lessons:0,total_lessons:1,progress:0}});
  if (p.startsWith('/api/quizzes/getquizuser/')) return reply(res,{data:{enrolledCourses:[],notEnrolledCourses:[]}});
  if (p.startsWith('/api/quiz-results/users/')) return reply(res,{results:[]});
  if (is(p,/^\/api\/(bookmarks|enrollments|quizzes|reviews|lessons|mentor-requests|quiz-results)(\/|$)/)) {
    return reply(res,{data:[],reviews:[],enrollments:[],bookmarks:[],requests:[],lessons:[]});
  }
  return reply(res,{error:'Endpoint chưa có trong fixture'},404);
}).listen(18787,'127.0.0.1',()=>console.log('Fixture LMS chỉ nghe loopback:18787'));
