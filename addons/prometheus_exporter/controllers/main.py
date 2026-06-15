from odoo import http
from odoo.http import request

class PrometheusExporter(http.Controller):
    @http.route('/metrics/api', type='http', auth='public', methods=['GET'])
    def metrics(self):
        response = '# HELP odoo_info Odoo instance info\n'
        response += '# TYPE odoo_info gauge\n'
        response += 'odoo_info{version="17.0"} 1\n'
        response += '# HELP odoo_db_info Database info\n'
        response += '# TYPE odoo_db_info gauge\n'
        response += 'odoo_db_info{name="%s"} 1\n' % request.db
        return http.Response(response, content_type='text/plain')
